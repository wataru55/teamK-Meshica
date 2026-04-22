package usecase

import (
	"context"

	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

type GetWaitingUserCountUseCase interface {
	Execute(ctx context.Context) (uint32, error)
}

type getWaitingUserCountUseCase struct {
	repository matchmakingrepository.MatchmakingRepository
}

func NewGetWaitingUserCountUseCase(repository matchmakingrepository.MatchmakingRepository) GetWaitingUserCountUseCase {
	return &getWaitingUserCountUseCase{repository: repository}
}

func (u *getWaitingUserCountUseCase) Execute(ctx context.Context) (uint32, error) {
	return u.repository.CountWaitingUsers(ctx)
}
