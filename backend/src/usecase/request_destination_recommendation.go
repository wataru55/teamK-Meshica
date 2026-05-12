package usecase

import (
	"context"
	"errors"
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

	if onStatus == nil {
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
		return err
	}

	party, err := u.partyRepository.FindByID(ctx, input.PartyID)
	if err != nil {
		return err
	}
	if party == nil {
		return ErrRequestDestinationRecommendationPartyNotFound
	}
	// TODO: このusecaseって確かにpartyに対する権限を検証する必要があるけど、
	// それと処理を分けて記述するのは変じゃね？
	if err := party.AssertCanReadMessages(input.RequesterID); err != nil {
		return err
	}

	requestedAtUnixMs := time.Now().UnixMilli()
	requestID, err := u.idGenerator.NewDestinationRecommendationRequestID()
	if err != nil {
		return err
	}
	span.SetAttributes(attribute.String("meshica.recommendation_request_id", requestID.Value()))

	recommendation, err := u.repository.FindByPartyID(ctx, input.PartyID)
	if err != nil {
		return err
	}
	if err := recommendation.ReserveRequest(requestID, input.RequesterID, requestedAtUnixMs, u.policy); err != nil {
		if !errors.Is(err, interactionmodel.ErrDestinationRecommendationRateLimited) &&
			!errors.Is(err, interactionmodel.ErrDestinationRecommendationRequestLimitExceeded) {
			return err
		}
		if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusRateLimited,
		}); err != nil {
			return err
		}
		if err := onStatus(RequestDestinationRecommendationStatusRateLimited); err != nil {
			return err
		}
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "rate_limited"))
		return nil
	}

	if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
		PartyID: input.PartyID,
		Status:  RequestDestinationRecommendationStatusInProgress,
	}); err != nil {
		return err
	}

	recommendedDestinationIDs := recommendation.RecommendedDestinationIDs()
	destinations, err := u.recommender.Recommend(ctx, DestinationRecommendationInput{
		PartyID:                 input.PartyID,
		RequesterID:             input.RequesterID,
		MaxDestinationCount:     interactionmodel.PartyDestinationRecommendationMaxDestinationCount,
		BlacklistDestinationIDs: recommendedDestinationIDs,
	})
	if err != nil {
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "failed"))
		_ = recommendation.RecordRecommendationFailure(requestID)
		_ = u.repository.Save(ctx, recommendation, nil)
		_ = u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusFailed,
		})
		if err := onStatus(RequestDestinationRecommendationStatusFailed); err != nil {
			return err
		}
		return nil
	}
	span.SetAttributes(attribute.Int("meshica.destination_count", len(destinations)))

	if err := recommendation.RecordRecommendationResult(requestID, destinationIDsFromDestinations(destinations)); err != nil {
		_ = recommendation.RecordRecommendationFailure(requestID)
		_ = u.repository.Save(ctx, recommendation, nil)
		_ = u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusFailed,
		})
		if err := onStatus(RequestDestinationRecommendationStatusFailed); err != nil {
			return err
		}
		return nil
	}

	if len(destinations) == 0 {
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "no_destination_found"))
		if err := u.repository.Save(ctx, recommendation, nil); err != nil {
			return err
		}
		if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusNoDestinationFound,
		}); err != nil {
			return err
		}
		if err := onStatus(RequestDestinationRecommendationStatusNoDestinationFound); err != nil {
			return err
		}
		return nil
	}

	if err := u.repository.Save(ctx, recommendation, destinations); err != nil {
		return err
	}
	if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
		PartyID:      input.PartyID,
		Status:       RequestDestinationRecommendationStatusSucceeded,
		Destinations: destinations,
	}); err != nil {
		return err
	}
	if err := onStatus(RequestDestinationRecommendationStatusSucceeded); err != nil {
		return err
	}
	span.SetAttributes(attribute.String("meshica.recommendation_outcome", "succeeded"))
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
