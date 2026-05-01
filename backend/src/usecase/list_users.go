package usecase

import (
	"context"
	"errors"

	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
	adminrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/repository"
	adminservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/service"
)

var ErrUserProfileQueryRepositoryNotConfigured = errors.New("user profile query repository is not configured")

type ListUsersInput struct {
	ExecutorUserID adminmodel.UserID
}

type ListUsersUseCase interface {
	Execute(ctx context.Context, input ListUsersInput) ([]*adminmodel.UserProfile, error)
}

type listUsersUseCase struct {
	userRepository             adminrepository.UserRepository
	userProfileQueryRepository adminrepository.UserProfileQueryRepository
	policy                     *adminservice.AdminPolicy
}

func NewListUsersUseCase(
	userRepository adminrepository.UserRepository,
	userProfileQueryRepository adminrepository.UserProfileQueryRepository,
) ListUsersUseCase {
	return &listUsersUseCase{
		userRepository:             userRepository,
		userProfileQueryRepository: userProfileQueryRepository,
		policy:                     adminservice.NewAdminPolicy(),
	}
}

func (u *listUsersUseCase) Execute(ctx context.Context, input ListUsersInput) ([]*adminmodel.UserProfile, error) {
	if u.userRepository == nil {
		return nil, ErrUserRepositoryNotConfigured
	}
	if u.userProfileQueryRepository == nil {
		return nil, ErrUserProfileQueryRepositoryNotConfigured
	}

	executor, err := u.userRepository.FindByUserID(ctx, input.ExecutorUserID)
	if err != nil {
		return nil, err
	}
	if executor == nil {
		return nil, adminmodel.ErrAdminExecutorNotFound
	}

	if u.policy.CanAccessSystem(executor) == nil {
		return u.userProfileQueryRepository.List(ctx)
	}

	if err := u.policy.CanAccessOrganization(executor, executor.OrganizationID()); err != nil {
		return nil, err
	}

	return u.userProfileQueryRepository.ListByOrganizationID(ctx, executor.OrganizationID())
}
