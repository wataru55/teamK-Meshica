package usecase

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
)

type GetUserProfileInput struct {
	LoginUserID communitymodel.UserID
	UserID      communitymodel.UserID
}

type GetUserProfileUseCase interface {
	Execute(ctx context.Context, input GetUserProfileInput) (*communitymodel.UserProfile, error)
}

type getUserProfileUseCase struct {
	userProfileQueryRepository communityrepository.UserProfileQueryRepository
	userRepository             communityrepository.UserRepository
}

func NewGetUserProfileUseCase(
	userProfileQueryRepository communityrepository.UserProfileQueryRepository,
	userRepository communityrepository.UserRepository,
) GetUserProfileUseCase {
	return &getUserProfileUseCase{
		userProfileQueryRepository: userProfileQueryRepository,
		userRepository:             userRepository,
	}
}

func (u *getUserProfileUseCase) Execute(ctx context.Context, input GetUserProfileInput) (*communitymodel.UserProfile, error) {
	loginUser, err := u.userRepository.FindByID(ctx, input.LoginUserID)
	if err != nil {
		return nil, err
	}
	if loginUser == nil {
		return nil, communitymodel.ErrUserNotFound
	}

	profile, err := u.userProfileQueryRepository.FindByUserID(ctx, input.UserID)
	if err != nil {
		return nil, err
	}
	if profile == nil {
		return nil, communitymodel.ErrUserProfileNotFound
	}

	if !loginUser.OrganizationID().Equal(profile.User.OrganizationID()) {
		return nil, communitymodel.ErrUserProfileForbidden
	}

	return profile, nil
}
