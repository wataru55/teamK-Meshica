package usecase

import (
	"context"
	"errors"
	"log/slog"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var (
	ErrRequestDestinationRecommendationPartyRepositoryNotConfigured = errors.New("party repository is not configured")
	ErrRequestDestinationRecommendationPolicyNotConfigured          = errors.New("destination recommendation policy is not configured")
	ErrRequestDestinationRecommendationRepositoryNotConfigured      = errors.New("destination recommendation repository is not configured")
	ErrRequestDestinationRecommendationRecommenderNotConfigured     = errors.New("destination recommender is not configured")
	ErrRequestDestinationRecommendationIDGeneratorNotConfigured     = errors.New("destination recommendation id generator is not configured")
	ErrRequestDestinationRecommendationNotifierNotConfigured        = errors.New("destination recommendation notifier is not configured")
	ErrRequestDestinationRecommendationStatusHandlerNotConfigured   = errors.New("destination recommendation status handler is not configured")
	ErrRequestDestinationRecommendationPartyNotFound                = errors.New("party is not found")
)

var requestDestinationRecommendationTracer = otel.Tracer("backend/src/usecase/request_destination_recommendation")

type RequestDestinationRecommendationStatus string

const (
	RequestDestinationRecommendationStatusInProgress         RequestDestinationRecommendationStatus = "in_progress"
	RequestDestinationRecommendationStatusSucceeded          RequestDestinationRecommendationStatus = "succeeded"
	RequestDestinationRecommendationStatusFailed             RequestDestinationRecommendationStatus = "failed"
	RequestDestinationRecommendationStatusRateLimited        RequestDestinationRecommendationStatus = "rate_limited"
	RequestDestinationRecommendationStatusNoDestinationFound RequestDestinationRecommendationStatus = "no_destination_found"
)

type RequestDestinationRecommendationInput struct {
	PartyID     interactionmodel.PartyID
	RequesterID interactionmodel.UserID
}

type DestinationRecommendationStatusHandler func(status RequestDestinationRecommendationStatus) error

type DestinationRecommendationIDGenerator interface {
	NewDestinationRecommendationRequestID() (interactionmodel.DestinationRecommendationRequestID, error)
}

type DestinationRecommendationNotificationInput struct {
	PartyID      interactionmodel.PartyID
	Status       RequestDestinationRecommendationStatus
	Destinations []interactionmodel.Destination
}

// TODO: usecase層に定義している意味がわからない
type DestinationRecommendationNotifier interface {
	Execute(ctx context.Context, input DestinationRecommendationNotificationInput) error
}

type RequestDestinationRecommendationUseCase interface {
	Execute(
		ctx context.Context,
		input RequestDestinationRecommendationInput,
		onStatus DestinationRecommendationStatusHandler,
	) error
}

type requestDestinationRecommendationUseCase struct {
	partyRepository interactionrepository.PartyRepository
	policy          interactionmodel.RecommendationRateLimitPolicy
	repository      interactionrepository.PartyDestinationRecommendationRepository
	idGenerator     DestinationRecommendationIDGenerator
	recommender     DestinationRecommender
	notifier        DestinationRecommendationNotifier
}

func NewRequestDestinationRecommendationUseCase(
	partyRepository interactionrepository.PartyRepository,
	policy interactionmodel.RecommendationRateLimitPolicy,
	repository interactionrepository.PartyDestinationRecommendationRepository,
	idGenerator DestinationRecommendationIDGenerator,
	recommender DestinationRecommender,
	notifier DestinationRecommendationNotifier,
) (RequestDestinationRecommendationUseCase, error) {
	if partyRepository == nil {
		return nil, ErrRequestDestinationRecommendationPartyRepositoryNotConfigured
	}
	if repository == nil {
		return nil, ErrRequestDestinationRecommendationRepositoryNotConfigured
	}
	if idGenerator == nil {
		return nil, ErrRequestDestinationRecommendationIDGeneratorNotConfigured
	}
	if recommender == nil {
		return nil, ErrRequestDestinationRecommendationRecommenderNotConfigured
	}
	if notifier == nil {
		return nil, ErrRequestDestinationRecommendationNotifierNotConfigured
	}

	return &requestDestinationRecommendationUseCase{
		partyRepository: partyRepository,
		policy:          policy,
		repository:      repository,
		idGenerator:     idGenerator,
		recommender:     recommender,
		notifier:        notifier,
	}, nil
}

func (u *requestDestinationRecommendationUseCase) Execute(
	ctx context.Context,
	input RequestDestinationRecommendationInput,
	onStatus DestinationRecommendationStatusHandler,
) (err error) {
	ctx, span := requestDestinationRecommendationTracer.Start(ctx, "RequestDestinationRecommendationUseCase.Execute")
	defer func() {
		if err != nil {
			recordRequestDestinationRecommendationUseCaseError(span, err)
		}
		span.End()
	}()
	span.SetAttributes(
		attribute.String("meshica.party_id", input.PartyID.Value()),
		attribute.String("meshica.requester_id", input.RequesterID.Value()),
	)

	logger := slog.With(
		"component", "request_destination_recommendation_usecase",
		"party_id", input.PartyID.Value(),
		"requester_id", input.RequesterID.Value(),
	)
	logger.Info("destination recommendation request started")

	if onStatus == nil {
		logger.Error("destination recommendation status handler is not configured")
		return ErrRequestDestinationRecommendationStatusHandlerNotConfigured
	}
	statusCount := 0
	originalOnStatus := onStatus
	onStatus = func(status RequestDestinationRecommendationStatus) error {
		statusCount++
		span.SetAttributes(
			attribute.String("meshica.last_status", string(status)),
			attribute.Int("meshica.status_count", statusCount),
		)
		span.AddEvent(
			"destination_recommendation.status",
			trace.WithAttributes(attribute.String("meshica.status", string(status))),
		)
		return originalOnStatus(status)
	}
	if err := onStatus(RequestDestinationRecommendationStatusInProgress); err != nil {
		logger.Error("failed to send initial in_progress stream status", "err", err)
		return err
	}
	logger.Info("initial in_progress stream status sent")

	party, err := u.partyRepository.FindByID(ctx, input.PartyID)
	if err != nil {
		logger.Error("failed to find party", "err", err)
		return err
	}
	if party == nil {
		logger.Warn("party not found")
		return ErrRequestDestinationRecommendationPartyNotFound
	}
	logger.Info("party found")
	// TODO: このusecaseって確かにpartyに対する権限を検証する必要があるけど、
	// それと処理を分けて記述するのは変じゃね？
	if err := party.AssertCanReadMessages(input.RequesterID); err != nil {
		logger.Warn("requester cannot read party messages", "err", err)
		return err
	}
	logger.Info("requester authorization confirmed")

	requestedAtUnixMs := time.Now().UnixMilli()
	requestID, err := u.idGenerator.NewDestinationRecommendationRequestID()
	if err != nil {
		logger.Error("failed to generate destination recommendation request id", "err", err)
		return err
	}
	span.SetAttributes(attribute.String("meshica.recommendation_request_id", requestID.Value()))
	logger = logger.With("request_id", requestID.Value(), "requested_at_unix_ms", requestedAtUnixMs)
	logger.Info("destination recommendation request id generated")

	recommendation, err := u.repository.FindByPartyID(ctx, input.PartyID)
	if err != nil {
		logger.Error("failed to load party destination recommendation aggregate", "err", err)
		return err
	}
	logger.Info(
		"party destination recommendation aggregate loaded",
		"request_count", len(recommendation.Requests()),
		"recommended_destination_ids", destinationIDValues(recommendation.RecommendedDestinationIDs()),
	)
	if err := recommendation.ReserveRequest(requestID, input.RequesterID, requestedAtUnixMs, u.policy); err != nil {
		if !errors.Is(err, interactionmodel.ErrDestinationRecommendationRateLimited) &&
			!errors.Is(err, interactionmodel.ErrDestinationRecommendationRequestLimitExceeded) {
			logger.Error("failed to reserve destination recommendation request", "err", err)
			return err
		}
		logger.Warn("destination recommendation request rejected by domain rule", "err", err)
		if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusRateLimited,
		}); err != nil {
			logger.Error("failed to notify rate_limited status", "err", err)
			return err
		}
		logger.Info("rate_limited notification sent")
		if err := onStatus(RequestDestinationRecommendationStatusRateLimited); err != nil {
			logger.Error("failed to send rate_limited stream status", "err", err)
			return err
		}
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "rate_limited"))
		logger.Info("rate_limited stream status sent")
		return nil
	}
	logger.Info("destination recommendation request reserved")

	if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
		PartyID: input.PartyID,
		Status:  RequestDestinationRecommendationStatusInProgress,
	}); err != nil {
		logger.Error("failed to notify in_progress status", "err", err)
		return err
	}
	logger.Info("in_progress notification sent")

	recommendedDestinationIDs := recommendation.RecommendedDestinationIDs()
	logger.Info(
		"calling destination recommender",
		"max_destination_count", interactionmodel.PartyDestinationRecommendationMaxDestinationCount,
		"blacklist_destination_ids", destinationIDValues(recommendedDestinationIDs),
	)
	destinations, err := u.recommender.Recommend(ctx, DestinationRecommendationInput{
		PartyID:                 input.PartyID,
		RequesterID:             input.RequesterID,
		MaxDestinationCount:     interactionmodel.PartyDestinationRecommendationMaxDestinationCount,
		BlacklistDestinationIDs: recommendedDestinationIDs,
	})
	if err != nil {
		logger.Error("destination recommender failed", "err", err)
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "failed"))
		if err := recommendation.RecordRecommendationFailure(requestID); err != nil {
			logger.Error("failed to record recommendation failure in aggregate", "err", err)
		}
		if err := u.repository.Save(ctx, recommendation, nil); err != nil {
			logger.Error("failed to save recommendation failure", "err", err)
		}
		if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusFailed,
		}); err != nil {
			logger.Error("failed to notify failed status after recommender error", "err", err)
		}
		if err := onStatus(RequestDestinationRecommendationStatusFailed); err != nil {
			logger.Error("failed to send failed stream status after recommender error", "err", err)
			return err
		}
		logger.Info("failed stream status sent after recommender error")
		return nil
	}
	logger.Info(
		"destination recommender returned",
		"destination_count", len(destinations),
		"destination_ids", destinationIDValuesFromDestinations(destinations),
	)
	span.SetAttributes(attribute.Int("meshica.destination_count", len(destinations)))

	if err := recommendation.RecordRecommendationResult(requestID, destinationIDsFromDestinations(destinations)); err != nil {
		logger.Error(
			"failed to record recommendation result in aggregate",
			"err", err,
			"destination_count", len(destinations),
			"destination_ids", destinationIDValuesFromDestinations(destinations),
		)
		if err := recommendation.RecordRecommendationFailure(requestID); err != nil {
			logger.Error("failed to record recommendation failure after result validation error", "err", err)
		}
		if err := u.repository.Save(ctx, recommendation, nil); err != nil {
			logger.Error("failed to save recommendation failure after result validation error", "err", err)
		}
		if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusFailed,
		}); err != nil {
			logger.Error("failed to notify failed status after result validation error", "err", err)
		}
		if err := onStatus(RequestDestinationRecommendationStatusFailed); err != nil {
			logger.Error("failed to send failed stream status after result validation error", "err", err)
			return err
		}
		logger.Info("failed stream status sent after result validation error")
		return nil
	}
	logger.Info("recommendation result recorded in aggregate")

	if len(destinations) == 0 {
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "no_destination_found"))
		if err := u.repository.Save(ctx, recommendation, nil); err != nil {
			logger.Error("failed to save no_destination_found result", "err", err)
			return err
		}
		logger.Info("no_destination_found result saved")
		if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusNoDestinationFound,
		}); err != nil {
			logger.Error("failed to notify no_destination_found status", "err", err)
			return err
		}
		logger.Info("no_destination_found notification sent")
		if err := onStatus(RequestDestinationRecommendationStatusNoDestinationFound); err != nil {
			logger.Error("failed to send no_destination_found stream status", "err", err)
			return err
		}
		logger.Info("no_destination_found stream status sent")
		return nil
	}

	if err := u.repository.Save(ctx, recommendation, destinations); err != nil {
		logger.Error(
			"failed to save successful recommendation result",
			"err", err,
			"destination_count", len(destinations),
			"destination_ids", destinationIDValuesFromDestinations(destinations),
		)
		return err
	}
	logger.Info(
		"successful recommendation result saved",
		"destination_count", len(destinations),
		"destination_ids", destinationIDValuesFromDestinations(destinations),
	)
	if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
		PartyID:      input.PartyID,
		Status:       RequestDestinationRecommendationStatusSucceeded,
		Destinations: destinations,
	}); err != nil {
		logger.Error("failed to notify succeeded status", "err", err)
		return err
	}
	logger.Info("succeeded notification sent")
	if err := onStatus(RequestDestinationRecommendationStatusSucceeded); err != nil {
		logger.Error("failed to send succeeded stream status", "err", err)
		return err
	}
	span.SetAttributes(attribute.String("meshica.recommendation_outcome", "succeeded"))
	logger.Info("destination recommendation request completed")
	return nil
}

func recordRequestDestinationRecommendationUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func destinationIDsFromDestinations(destinations []interactionmodel.Destination) []interactionmodel.DestinationID {
	destinationIDs := make([]interactionmodel.DestinationID, 0, len(destinations))
	for _, destination := range destinations {
		destinationIDs = append(destinationIDs, destination.ID())
	}
	return destinationIDs
}

func destinationIDValues(destinationIDs []interactionmodel.DestinationID) []string {
	values := make([]string, 0, len(destinationIDs))
	for _, destinationID := range destinationIDs {
		values = append(values, destinationID.Value())
	}
	return values
}

func destinationIDValuesFromDestinations(destinations []interactionmodel.Destination) []string {
	values := make([]string, 0, len(destinations))
	for _, destination := range destinations {
		values = append(values, destination.ID().Value())
	}
	return values
}
