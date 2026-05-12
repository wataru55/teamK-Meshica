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
	ErrRequestTopicRecommendationPartyRepositoryNotConfigured = errors.New("party repository is not configured")
	ErrRequestTopicRecommendationRepositoryNotConfigured      = errors.New("topic recommendation repository is not configured")
	ErrRequestTopicRecommendationGeneratorNotConfigured       = errors.New("topic generator is not configured")
	ErrRequestTopicRecommendationIDGeneratorNotConfigured     = errors.New("topic recommendation id generator is not configured")
	ErrRequestTopicRecommendationNotifierNotConfigured        = errors.New("topic recommendation notifier is not configured")
	ErrRequestTopicRecommendationStatusHandlerNotConfigured   = errors.New("topic recommendation status handler is not configured")
	ErrRequestTopicRecommendationPartyNotFound                = errors.New("party is not found")
)

var requestTopicRecommendationTracer = otel.Tracer("backend/src/usecase/request_topic_recommendation")

type RequestTopicRecommendationStatus string

const (
	RequestTopicRecommendationStatusInProgress  RequestTopicRecommendationStatus = "in_progress"
	RequestTopicRecommendationStatusSucceeded   RequestTopicRecommendationStatus = "succeeded"
	RequestTopicRecommendationStatusFailed      RequestTopicRecommendationStatus = "failed"
	RequestTopicRecommendationStatusRateLimited RequestTopicRecommendationStatus = "rate_limited"
)

type RequestTopicRecommendationInput struct {
	PartyID     interactionmodel.PartyID
	RequesterID interactionmodel.UserID
}

type TopicRecommendationStatusHandler func(status RequestTopicRecommendationStatus) error

type TopicRecommendationIDGenerator interface {
	NewTopicRecommendationRequestID() (interactionmodel.TopicRecommendationRequestID, error)
}

type TopicRecommendationNotificationInput struct {
	PartyID interactionmodel.PartyID
	Status  RequestTopicRecommendationStatus
	Topics  interactionmodel.GeneratedTopics
}

type TopicRecommendationNotifier interface {
	Execute(ctx context.Context, input TopicRecommendationNotificationInput) error
}

type RequestTopicRecommendationUseCase interface {
	Execute(
		ctx context.Context,
		input RequestTopicRecommendationInput,
		onStatus TopicRecommendationStatusHandler,
	) error
}

type requestTopicRecommendationUseCase struct {
	partyRepository interactionrepository.PartyRepository
	policy          interactionmodel.RecommendationRateLimitPolicy
	repository      interactionrepository.PartyTopicRecommendationRepository
	idGenerator     TopicRecommendationIDGenerator
	generator       TopicGenerator
	notifier        TopicRecommendationNotifier
}

func NewRequestTopicRecommendationUseCase(
	partyRepository interactionrepository.PartyRepository,
	policy interactionmodel.RecommendationRateLimitPolicy,
	repository interactionrepository.PartyTopicRecommendationRepository,
	idGenerator TopicRecommendationIDGenerator,
	generator TopicGenerator,
	notifier TopicRecommendationNotifier,
) (RequestTopicRecommendationUseCase, error) {
	if partyRepository == nil {
		return nil, ErrRequestTopicRecommendationPartyRepositoryNotConfigured
	}
	if repository == nil {
		return nil, ErrRequestTopicRecommendationRepositoryNotConfigured
	}
	if idGenerator == nil {
		return nil, ErrRequestTopicRecommendationIDGeneratorNotConfigured
	}
	if generator == nil {
		return nil, ErrRequestTopicRecommendationGeneratorNotConfigured
	}
	if notifier == nil {
		return nil, ErrRequestTopicRecommendationNotifierNotConfigured
	}

	return &requestTopicRecommendationUseCase{
		partyRepository: partyRepository,
		policy:          policy,
		repository:      repository,
		idGenerator:     idGenerator,
		generator:       generator,
		notifier:        notifier,
	}, nil
}

func (u *requestTopicRecommendationUseCase) Execute(
	ctx context.Context,
	input RequestTopicRecommendationInput,
	onStatus TopicRecommendationStatusHandler,
) (err error) {
	ctx, span := requestTopicRecommendationTracer.Start(ctx, "RequestTopicRecommendationUseCase.Execute")
	defer func() {
		if err != nil {
			recordRequestTopicRecommendationUseCaseError(span, err)
		}
		span.End()
	}()
	span.SetAttributes(
		attribute.String("meshica.party_id", input.PartyID.Value()),
		attribute.String("meshica.requester_id", input.RequesterID.Value()),
	)

	if onStatus == nil {
		return ErrRequestTopicRecommendationStatusHandlerNotConfigured
	}
	statusCount := 0
	originalOnStatus := onStatus
	onStatus = func(status RequestTopicRecommendationStatus) error {
		statusCount++
		span.SetAttributes(
			attribute.String("meshica.last_status", string(status)),
			attribute.Int("meshica.status_count", statusCount),
		)
		span.AddEvent(
			"topic_recommendation.status",
			trace.WithAttributes(attribute.String("meshica.status", string(status))),
		)
		return originalOnStatus(status)
	}
	if err := onStatus(RequestTopicRecommendationStatusInProgress); err != nil {
		return err
	}

	party, err := u.partyRepository.FindByID(ctx, input.PartyID)
	if err != nil {
		return err
	}
	if party == nil {
		return ErrRequestTopicRecommendationPartyNotFound
	}
	if err := party.AssertCanReadMessages(input.RequesterID); err != nil {
		return err
	}

	requestedAtUnixMs := time.Now().UnixMilli()
	requestID, err := u.idGenerator.NewTopicRecommendationRequestID()
	if err != nil {
		return err
	}
	span.SetAttributes(attribute.String("meshica.recommendation_request_id", requestID.Value()))

	recommendation, err := u.loadRecommendation(ctx, input.PartyID)
	if err != nil {
		return err
	}

	if err := recommendation.ReserveRequest(requestID, input.RequesterID, requestedAtUnixMs, u.policy); err != nil {
		if !errors.Is(err, interactionmodel.ErrTopicRecommendationRateLimited) {
			return err
		}
		if err := u.notifier.Execute(ctx, TopicRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestTopicRecommendationStatusRateLimited,
		}); err != nil {
			return err
		}
		if err := onStatus(RequestTopicRecommendationStatusRateLimited); err != nil {
			return err
		}
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "rate_limited"))
		return nil
	}

	if err := u.repository.Save(ctx, recommendation); err != nil {
		return err
	}

	if err := u.notifier.Execute(ctx, TopicRecommendationNotificationInput{
		PartyID: input.PartyID,
		Status:  RequestTopicRecommendationStatusInProgress,
	}); err != nil {
		return err
	}

	generatedTopics, err := u.generator.Generate(ctx, TopicGenerationInput{
		PartyID:    input.PartyID,
		TopicCount: interactionmodel.PartyTopicRecommendationTopicCount,
	})
	if err != nil {
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "failed"))
		return u.recordFailure(ctx, recommendation, requestID, input.PartyID, onStatus)
	}

	topics, err := interactionmodel.NewGeneratedTopics(generatedTopics)
	if err != nil {
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "failed"))
		return u.recordFailure(ctx, recommendation, requestID, input.PartyID, onStatus)
	}
	span.SetAttributes(attribute.Int("meshica.topic_count", len(generatedTopics)))

	if err := recommendation.RecordRecommendationResult(requestID, topics); err != nil {
		span.SetAttributes(attribute.String("meshica.recommendation_outcome", "failed"))
		return u.recordFailure(ctx, recommendation, requestID, input.PartyID, onStatus)
	}

	if err := u.repository.Save(ctx, recommendation); err != nil {
		return err
	}
	if err := u.notifier.Execute(ctx, TopicRecommendationNotificationInput{
		PartyID: input.PartyID,
		Status:  RequestTopicRecommendationStatusSucceeded,
		Topics:  topics,
	}); err != nil {
		return err
	}
	if err := onStatus(RequestTopicRecommendationStatusSucceeded); err != nil {
		return err
	}
	span.SetAttributes(attribute.String("meshica.recommendation_outcome", "succeeded"))
	return nil
}

func recordRequestTopicRecommendationUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func (u *requestTopicRecommendationUseCase) loadRecommendation(
	ctx context.Context,
	partyID interactionmodel.PartyID,
) (*interactionmodel.PartyTopicRecommendation, error) {
	recommendation, err := u.repository.FindByPartyID(ctx, partyID)
	if err != nil {
		return nil, err
	}
	if recommendation != nil {
		return recommendation, nil
	}

	emptyRecommendation, err := interactionmodel.NewPartyTopicRecommendation(partyID, nil)
	if err != nil {
		return nil, err
	}
	return &emptyRecommendation, nil
}

func (u *requestTopicRecommendationUseCase) recordFailure(
	ctx context.Context,
	recommendation *interactionmodel.PartyTopicRecommendation,
	requestID interactionmodel.TopicRecommendationRequestID,
	partyID interactionmodel.PartyID,
	onStatus TopicRecommendationStatusHandler,
) error {
	if err := recommendation.RecordRecommendationFailure(requestID); err != nil {
		return err
	}
	if err := u.repository.Save(ctx, recommendation); err != nil {
		return err
	}
	if err := u.notifier.Execute(ctx, TopicRecommendationNotificationInput{
		PartyID: partyID,
		Status:  RequestTopicRecommendationStatusFailed,
	}); err != nil {
		return err
	}
	if err := onStatus(RequestTopicRecommendationStatusFailed); err != nil {
		return err
	}
	return nil
}
