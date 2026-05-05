package usecase

import (
	"context"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

type StartMatchmakingV2Repository interface {
	FindActivePartyByUserIDSince(ctx context.Context, userID matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error)
	GetMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error)
	StartWaitingWithBuddyByUserID(ctx context.Context, userID matchmakingmodel.UserID) error
}

type StartMatchmakingV2UseCase interface {
	Execute(ctx context.Context, input StartMatchmakingV2Input) (*matchmakingmodel.PartyID, error)
	Watch(ctx context.Context, input StartMatchmakingV2Input) (StartMatchmakingWatchResult, error)
}

type StartMatchmakingV2Input struct {
	UserID      matchmakingmodel.UserID
	RequestedAt time.Time
	Latitude    float64
	Longitude   float64
}

type startMatchmakingV2UseCase struct {
	repository         StartMatchmakingV2Repository
	watchRepository    matchmakingrepository.StartMatchmakingV2WatchQueryRepository
	locationRepository buddyrepository.BuddyLocationRepository
}

func NewStartMatchmakingV2UseCase(
	repository StartMatchmakingV2Repository,
	watchRepository matchmakingrepository.StartMatchmakingV2WatchQueryRepository,
	locationRepository buddyrepository.BuddyLocationRepository,
) StartMatchmakingV2UseCase {
	return &startMatchmakingV2UseCase{
		repository:         repository,
		watchRepository:    watchRepository,
		locationRepository: locationRepository,
	}
}

func (u *startMatchmakingV2UseCase) Execute(ctx context.Context, input StartMatchmakingV2Input) (*matchmakingmodel.PartyID, error) {
	if err := validateLocation(input.Latitude, input.Longitude); err != nil {
		return nil, err
	}

	partyID, err := u.repository.FindActivePartyByUserIDSince(ctx, input.UserID, input.RequestedAt)
	if err != nil {
		return nil, err
	}
	if partyID != nil {
		return partyID, nil
	}

	if err := u.updateLocationIfNeeded(ctx, input); err != nil {
		return nil, err
	}

	if err := u.repository.StartWaitingWithBuddyByUserID(ctx, input.UserID); err != nil {
		return nil, err
	}

	return nil, nil
}

func (u *startMatchmakingV2UseCase) updateLocationIfNeeded(ctx context.Context, input StartMatchmakingV2Input) error {
	userID := buddymodel.NewUserID(input.UserID.Value())
	hasBuddyAndLocation, err := u.locationRepository.HasBuddyAndLocation(ctx, userID)
	if err != nil {
		return err
	}
	if hasBuddyAndLocation {
		return nil
	}
	return u.locationRepository.UpdateUserLocation(ctx, userID, input.Latitude, input.Longitude)
}

func (u *startMatchmakingV2UseCase) Watch(ctx context.Context, input StartMatchmakingV2Input) (StartMatchmakingWatchResult, error) {
	snapshot, err := u.watchRepository.GetStartMatchmakingV2WatchSnapshot(ctx, input.UserID, input.RequestedAt)
	if err != nil {
		return StartMatchmakingWatchResult{}, err
	}
	if snapshot.PartyID != nil {
		return StartMatchmakingWatchResult{PartyID: snapshot.PartyID}, nil
	}

	if snapshot.MatchMakingStatus.Value() != matchmakingmodel.MatchMakingStatusWaiting {
		return StartMatchmakingWatchResult{Canceled: true}, nil
	}

	return StartMatchmakingWatchResult{}, nil
}
