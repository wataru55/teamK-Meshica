package usecase

import (
	"context"

	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
	adminrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/repository"
	adminservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/service"
)

type UpdateUserActivationInput struct {
	ExecutorUserID adminmodel.UserID
	UserID         adminmodel.UserID
	IsActive       adminmodel.ActiveStatus
}

type UpdateUserActivationUseCase interface {
	Execute(ctx context.Context, input UpdateUserActivationInput) error
}

type updateUserActivationUseCase struct {
	userRepository adminrepository.UserRepository
	policy         *adminservice.AdminPolicy
}

func NewUpdateUserActivationUseCase(userRepository adminrepository.UserRepository) UpdateUserActivationUseCase {
	return &updateUserActivationUseCase{
		userRepository: userRepository,
		policy:         adminservice.NewAdminPolicy(),
	}
}

func (u *updateUserActivationUseCase) Execute(ctx context.Context, input UpdateUserActivationInput) error {
	if u.userRepository == nil {
		return ErrUserRepositoryNotConfigured
	}

	executor, err := u.userRepository.FindByUserID(ctx, input.ExecutorUserID)
	if err != nil {
		return err
	}
	if executor == nil {
		return adminmodel.ErrAdminExecutorNotFound
	}

	var target *adminmodel.User
	if u.policy.CanAccessSystem(executor) == nil {
		target, err = u.userRepository.FindByUserID(ctx, input.UserID)
	} else {
		if err := u.policy.CanAccessOrganization(executor, executor.OrganizationID()); err != nil {
			return err
		}
		target, err = u.userRepository.FindByUserIDAndOrganizationID(
			ctx,
			input.UserID,
			executor.OrganizationID(),
		)
	}
	if err != nil {
		return err
	}
	if target == nil {
		return adminmodel.ErrManagedUserNotFound
	}

	if err := target.UpdateActivation(input.IsActive); err != nil {
		return err
	}

	return u.userRepository.Update(ctx, target)
}
