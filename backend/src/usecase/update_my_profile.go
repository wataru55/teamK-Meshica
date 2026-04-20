package usecase

import (
	"context"
	"errors"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
)

var ErrUserRepositoryNotConfigured = errors.New("user repository is not configured")

type UpdateMyProfileInput struct {
	UserID communitymodel.UserID
	Name   *communitymodel.UserName
	Bio    *communitymodel.UserBio
}

type UpdateMyProfileUseCase interface {
	Execute(ctx context.Context, input UpdateMyProfileInput) (*communitymodel.UserProfile, error)
}

type updateMyProfileUseCase struct {
	userRepository         communityrepository.UserRepository
	organizationRepository communityrepository.OrganizationRepository
}

func NewUpdateMyProfileUseCase(
	userRepository communityrepository.UserRepository,
	organizationRepository communityrepository.OrganizationRepository,
) UpdateMyProfileUseCase {
	return &updateMyProfileUseCase{
		userRepository:         userRepository,
		organizationRepository: organizationRepository,
	}
}

func (u *updateMyProfileUseCase) Execute(ctx context.Context, input UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
	if u.userRepository == nil {
		return nil, ErrUserRepositoryNotConfigured
	}

	user, err := u.userRepository.FindByID(ctx, input.UserID)
	if err != nil {
		return nil, err
	}
	if user == nil {
		return nil, communitymodel.ErrUserNotFound
	}

	// TODO: avatarPathを対応する
	if err := user.UpdateProfile(input.Name, input.Bio, nil); err != nil {
		return nil, err
	}

	if err := u.userRepository.Save(ctx, user); err != nil {
		return nil, err
	}

	var organization *communitymodel.Organization
	if u.organizationRepository != nil {
		organization, err = u.organizationRepository.FindByID(ctx, user.OrganizationID())
		if err != nil {
			return nil, err
		}
	}

	return &communitymodel.UserProfile{
		User:         user,
		Organization: organization,
	}, nil
}
