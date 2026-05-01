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
		return onStatus(RequestDestinationRecommendationStatusRateLimited)
	}

	if err := u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
		PartyID: input.PartyID,
		Status:  RequestDestinationRecommendationStatusInProgress,
	}); err != nil {
		return err
	}

	destinations, err := u.recommender.Recommend(ctx, DestinationRecommendationInput{
		PartyID:                 input.PartyID,
		RequesterID:             input.RequesterID,
		MaxDestinationCount:     interactionmodel.PartyDestinationRecommendationMaxDestinationCount,
		BlacklistDestinationIDs: recommendation.RecommendedDestinationIDs(),
	})
	if err != nil {
		_ = recommendation.RecordRecommendationFailure(requestID)
		_ = u.repository.Save(ctx, recommendation, nil)
		_ = u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusFailed,
		})
		return onStatus(RequestDestinationRecommendationStatusFailed)
	}

	if err := recommendation.RecordRecommendationResult(requestID, destinationIDsFromDestinations(destinations)); err != nil {
		_ = recommendation.RecordRecommendationFailure(requestID)
		_ = u.repository.Save(ctx, recommendation, nil)
		_ = u.notifier.Execute(ctx, DestinationRecommendationNotificationInput{
			PartyID: input.PartyID,
			Status:  RequestDestinationRecommendationStatusFailed,
		})
		return onStatus(RequestDestinationRecommendationStatusFailed)
	}

	if len(destinations) == 0 {
		if err := u.repository.Save(ctx, recommendation, nil); err != nil {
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
	return onStatus(RequestDestinationRecommendationStatusSucceeded)
}

func destinationIDsFromDestinations(destinations []interactionmodel.Destination) []interactionmodel.DestinationID {
	destinationIDs := make([]interactionmodel.DestinationID, 0, len(destinations))
	for _, destination := range destinations {
		destinationIDs = append(destinationIDs, destination.ID())
	}
	return destinationIDs
}
