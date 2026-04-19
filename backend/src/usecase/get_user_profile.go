package usecase

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
)

type GetUserProfileUseCase interface {
	Execute(ctx context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error)
}

type getUserProfileUseCase struct {
	userProfileQueryRepository communityrepository.UserProfileQueryRepository
}

func NewGetUserProfileUseCase(userProfileQueryRepository communityrepository.UserProfileQueryRepository) GetUserProfileUseCase {
	return &getUserProfileUseCase{
		userProfileQueryRepository: userProfileQueryRepository,
	}
}

func (u *getUserProfileUseCase) Execute(ctx context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error) {
	return u.userProfileQueryRepository.FindByUserID(ctx, userID)
}
