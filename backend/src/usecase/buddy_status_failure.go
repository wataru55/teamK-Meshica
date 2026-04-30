package usecase

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
)

type BuddyStatusFailureUseCase interface {
	Get(ctx context.Context, userID buddymodel.UserID) (*buddymodel.BuddyStatusFailure, error)
	Clear(ctx context.Context, userID buddymodel.UserID) error
}

type buddyStatusFailureUseCase struct {
	repository buddyrepository.BuddyStatusFailureRepository
}

func NewBuddyStatusFailureUseCase(repository buddyrepository.BuddyStatusFailureRepository) BuddyStatusFailureUseCase {
	return &buddyStatusFailureUseCase{repository: repository}
}

func (u *buddyStatusFailureUseCase) Get(ctx context.Context, userID buddymodel.UserID) (*buddymodel.BuddyStatusFailure, error) {
	return u.repository.FindByUserID(ctx, userID)
}

func (u *buddyStatusFailureUseCase) Clear(ctx context.Context, userID buddymodel.UserID) error {
	return u.repository.ClearByUserID(ctx, userID)
}
