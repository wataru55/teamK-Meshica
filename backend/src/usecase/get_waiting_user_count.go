package usecase

import (
	"context"
	"time"

	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

type WaitingUserCountSnapshot struct {
	Count     uint32
	CountedAt time.Time
}

type GetWaitingUserCountInput struct {
	Latitude  float64
	Longitude float64
}

type GetWaitingUserCountUseCase interface {
	Execute(ctx context.Context, input GetWaitingUserCountInput) (*WaitingUserCountSnapshot, error)
}

type getWaitingUserCountUseCase struct {
	repository matchmakingrepository.MatchmakingRepository
	now        func() time.Time
}

func NewGetWaitingUserCountUseCase(repository matchmakingrepository.MatchmakingRepository) GetWaitingUserCountUseCase {
	return newGetWaitingUserCountUseCase(repository, time.Now)
}

func newGetWaitingUserCountUseCase(
	repository matchmakingrepository.MatchmakingRepository,
	now func() time.Time,
) GetWaitingUserCountUseCase {
	return &getWaitingUserCountUseCase{
		repository: repository,
		now:        now,
	}
}

func (u *getWaitingUserCountUseCase) Execute(ctx context.Context, input GetWaitingUserCountInput) (*WaitingUserCountSnapshot, error) {
	// TODO: use location once waiting count supports area-based filtering.
	_ = input

	count, err := u.repository.CountWaitingUsers(ctx)
	if err != nil {
		return nil, err
	}

	return &WaitingUserCountSnapshot{
		Count:     count,
		CountedAt: u.now(),
	}, nil
}
