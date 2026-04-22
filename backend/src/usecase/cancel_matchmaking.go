package usecase

import (
	"context"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

type CancelMatchmakingUseCase interface {
	Execute(ctx context.Context, userID matchmakingmodel.UserID) error
}

type cancelMatchmakingUseCase struct {
	repository matchmakingrepository.MatchmakingRepository
}

func NewCancelMatchmakingUseCase(repository matchmakingrepository.MatchmakingRepository) CancelMatchmakingUseCase {
	return &cancelMatchmakingUseCase{repository: repository}
}

func (u *cancelMatchmakingUseCase) Execute(ctx context.Context, userID matchmakingmodel.UserID) error {
	status, err := u.repository.GetMatchMakingStatusByUserID(ctx, userID)
	if err != nil {
		return err
	}
	if status.Value() != matchmakingmodel.MatchMakingStatusWaiting {
		return nil
	}

	noneStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusNone)
	if err != nil {
		return err
	}

	return u.repository.UpdateMatchMakingStatusByUserID(ctx, userID, noneStatus)
}
