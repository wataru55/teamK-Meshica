package usecase

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

var ErrListPartiesQueryRepositoryNotConfigured = errors.New("list parties query repository is not configured")

type ListPartiesInput struct {
	UserID interactionmodel.UserID
}

type ListPartiesUseCase interface {
	Execute(ctx context.Context, input ListPartiesInput) ([]interactionrepository.ListPartiesSummary, error)
}

type listPartiesUseCase struct {
	queryRepository interactionrepository.ListPartiesQueryRepository
}

func NewListPartiesUseCase(queryRepository interactionrepository.ListPartiesQueryRepository) ListPartiesUseCase {
	return &listPartiesUseCase{
		queryRepository: queryRepository,
	}
}

func (u *listPartiesUseCase) Execute(ctx context.Context, input ListPartiesInput) ([]interactionrepository.ListPartiesSummary, error) {
	if u.queryRepository == nil {
		return nil, ErrListPartiesQueryRepositoryNotConfigured
	}

	return u.queryRepository.ListPartiesByUserID(ctx, input.UserID)
}
