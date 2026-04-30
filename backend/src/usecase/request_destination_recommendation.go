package usecase

import (
	"context"
	"errors"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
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

type DestinationRecommendationRateLimitPolicy interface {
	CanRequest(lastRequest *interactionmodel.DestinationRecommendationRequest, requestedAtUnixMs int64) bool
}

type DestinationRecommendationRequestRepository interface {
	FindLatestByPartyID(ctx context.Context, partyID interactionmodel.PartyID) (*interactionmodel.DestinationRecommendationRequest, error)
	Create(ctx context.Context, request interactionmodel.DestinationRecommendationRequest) error
}

type DestinationRecommendationIDGenerator interface {
	NewDestinationRecommendationRequestID() (interactionmodel.DestinationRecommendationRequestID, error)
}

type DestinationRecommender interface {
	Recommend(
		ctx context.Context,
		partyID interactionmodel.PartyID,
		requesterID interactionmodel.UserID,
	) ([]interactionmodel.Destination, error)
}

type DestinationRecommendationNotificationInput struct {
	PartyID      interactionmodel.PartyID
	Status       RequestDestinationRecommendationStatus
	Destinations []interactionmodel.Destination
}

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
	policy          DestinationRecommendationRateLimitPolicy
	repository      DestinationRecommendationRequestRepository
	idGenerator     DestinationRecommendationIDGenerator
	recommender     DestinationRecommender
	notifier        DestinationRecommendationNotifier
}

func NewRequestDestinationRecommendationUseCase(
	partyRepository interactionrepository.PartyRepository,
	policy DestinationRecommendationRateLimitPolicy,
	repository DestinationRecommendationRequestRepository,
	idGenerator DestinationRecommendationIDGenerator,
	recommender DestinationRecommender,
	notifier DestinationRecommendationNotifier,
) (RequestDestinationRecommendationUseCase, error) {
	if partyRepository == nil {
		return nil, ErrRequestDestinationRecommendationPartyRepositoryNotConfigured
	}
	if policy == nil {
		return nil, ErrRequestDestinationRecommendationPolicyNotConfigured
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
) error {
	if onStatus == nil {
		return ErrRequestDestinationRecommendationStatusHandlerNotConfigured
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
	if err := party.AssertCanReadMessages(input.RequesterID); err != nil {
		return err
	}

	requestedAtUnixMs := time.Now().UnixMilli()
	lastRequest, err := u.repository.FindLatestByPartyID(ctx, input.PartyID)
	if err != nil {
		return err
	}
	if !u.policy.CanRequest(lastRequest, requestedAtUnixMs) {
		if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusRateLimited,
		}); err != nil {
			return err
		}
		return onStatus(RequestDestinationRecommendationStatusRateLimited)
	}

	if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
		PartyID: input.PartyID,
		Status:  RequestDestinationRecommendationStatusInProgress,
	}); err != nil {
		return err
	}

	destinations, err := u.recommender.Recommend(ctx, input.PartyID, input.RequesterID)
	if err != nil {
		_ = u.persistRequest(ctx, input, requestedAtUnixMs, interactionmodel.DestinationRecommendationOutcomeFailed)
		_ = u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusFailed,
		})
		return onStatus(RequestDestinationRecommendationStatusFailed)
	}

	if len(destinations) == 0 {
		if err := u.persistRequest(ctx, input, requestedAtUnixMs, interactionmodel.DestinationRecommendationOutcomeNoDestinationFound); err != nil {
			return err
		}
		if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusNoDestinationFound,
		}); err != nil {
			return err
		}
		return onStatus(RequestDestinationRecommendationStatusNoDestinationFound)
	}

	if err := u.persistRequest(ctx, input, requestedAtUnixMs, interactionmodel.DestinationRecommendationOutcomeSucceeded); err != nil {
		return err
	}
	if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
		PartyID:      input.PartyID,
		Status:       RequestDestinationRecommendationStatusSucceeded,
		Destinations: destinations,
	}); err != nil {
		return err
	}
	return onStatus(RequestDestinationRecommendationStatusSucceeded)
}

func (u *requestDestinationRecommendationUseCase) persistRequest(
	ctx context.Context,
	input RequestDestinationRecommendationInput,
	requestedAtUnixMs int64,
	outcomeValue string,
) error {
	requestID, err := u.idGenerator.NewDestinationRecommendationRequestID()
	if err != nil {
		return err
	}

	outcome, err := interactionmodel.NewDestinationRecommendationOutcome(outcomeValue)
	if err != nil {
		return err
	}

	return u.repository.Create(ctx, interactionmodel.NewDestinationRecommendationRequest(
		requestID,
		input.PartyID,
		input.RequesterID,
		requestedAtUnixMs,
		outcome,
	))
}
