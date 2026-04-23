package usecase

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

type DeleteMyBuddyUseCase interface {
	Execute(ctx context.Context, userID buddymodel.UserID) error
}

type deleteMyBuddyUseCase struct {
	buddyRepository       buddyrepository.BuddyRepository
	matchmakingRepository matchmakingrepository.MatchmakingRepository
}

func NewDeleteMyBuddyUseCase(
	buddyRepository buddyrepository.BuddyRepository,
	matchmakingRepository matchmakingrepository.MatchmakingRepository,
) DeleteMyBuddyUseCase {
	return &deleteMyBuddyUseCase{
		buddyRepository:       buddyRepository,
		matchmakingRepository: matchmakingRepository,
	}
}

func (u *deleteMyBuddyUseCase) Execute(ctx context.Context, userID buddymodel.UserID) error {
	status, err := u.matchmakingRepository.GetMatchMakingStatusByUserID(ctx, matchmakingmodel.NewUserID(userID.Value()))
	if err != nil {
		return err
	}
	if status.Value() == matchmakingmodel.MatchMakingStatusWaiting {
		return ErrBuddyOperationNotAllowedWhileWaiting
	}

	buddy, err := u.buddyRepository.FindByUserID(ctx, userID)
	if err != nil {
		return err
	}
	if buddy == nil {
		return nil
	}

	return u.buddyRepository.Delete(ctx, buddy.ID())
}
