package usecase

import (
	"context"

	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
	adminrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/repository"
	adminservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/service"
)

type SearchUsersInput struct {
	ExecutorUserID adminmodel.UserID
	UserID         *adminmodel.UserID
	Email          *adminmodel.Email
	Name           *adminmodel.UserName
}

type SearchUsersUseCase interface {
	Execute(ctx context.Context, input SearchUsersInput) ([]*adminmodel.UserProfile, error)
}

type searchUsersUseCase struct {
	userRepository             adminrepository.UserRepository
	userProfileQueryRepository adminrepository.UserProfileQueryRepository
	policy                     *adminservice.AdminPolicy
}

func NewSearchUsersUseCase(
	userRepository adminrepository.UserRepository,
	userProfileQueryRepository adminrepository.UserProfileQueryRepository,
) SearchUsersUseCase {
	return &searchUsersUseCase{
		userRepository:             userRepository,
		userProfileQueryRepository: userProfileQueryRepository,
		policy:                     adminservice.NewAdminPolicy(),
	}
}

func (u *searchUsersUseCase) Execute(ctx context.Context, input SearchUsersInput) ([]*adminmodel.UserProfile, error) {
	if input.searchCriteriaCount() != 1 {
		return nil, adminmodel.ErrUserSearchCriteriaRequired
	}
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
		switch {
		case input.UserID != nil:
			return singleUserProfileResult(u.userProfileQueryRepository.FindByUserID(ctx, *input.UserID))
		case input.Email != nil:
			return singleUserProfileResult(u.userProfileQueryRepository.FindByEmail(ctx, *input.Email))
		case input.Name != nil:
			return u.userProfileQueryRepository.SearchByName(ctx, *input.Name)
		default:
			return nil, adminmodel.ErrUserSearchCriteriaRequired
		}
	}

	if err := u.policy.CanAccessOrganization(executor, executor.OrganizationID()); err != nil {
		return nil, err
	}

	organizationID := executor.OrganizationID()
	switch {
	case input.UserID != nil:
		return singleUserProfileResult(
			u.userProfileQueryRepository.FindByUserIDAndOrganizationID(ctx, *input.UserID, organizationID),
		)
	case input.Email != nil:
		return singleUserProfileResult(
			u.userProfileQueryRepository.FindByEmailAndOrganizationID(ctx, *input.Email, organizationID),
		)
	case input.Name != nil:
		return u.userProfileQueryRepository.SearchByNameAndOrganizationID(ctx, *input.Name, organizationID)
	default:
		return nil, adminmodel.ErrUserSearchCriteriaRequired
	}
}

func (i SearchUsersInput) searchCriteriaCount() int {
	count := 0
	if i.UserID != nil {
		count++
	}
	if i.Email != nil {
		count++
	}
	if i.Name != nil {
		count++
	}

	return count
}

func singleUserProfileResult(
	userProfile *adminmodel.UserProfile,
	err error,
) ([]*adminmodel.UserProfile, error) {
	if err != nil {
		return nil, err
	}
	if userProfile == nil {
		return []*adminmodel.UserProfile{}, nil
	}

	return []*adminmodel.UserProfile{userProfile}, nil
}
