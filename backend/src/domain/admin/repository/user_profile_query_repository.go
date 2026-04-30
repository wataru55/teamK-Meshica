package repository

import (
	"context"

	model "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
)

type UserProfileQueryRepository interface {
	List(ctx context.Context) ([]*model.UserProfile, error)
	ListByOrganizationID(ctx context.Context, organizationID model.OrganizationID) ([]*model.UserProfile, error)
	FindByUserID(ctx context.Context, userID model.UserID) (*model.UserProfile, error)
	FindByUserIDAndOrganizationID(
		ctx context.Context,
		userID model.UserID,
		organizationID model.OrganizationID,
	) (*model.UserProfile, error)
	FindByEmail(ctx context.Context, email model.Email) (*model.UserProfile, error)
	FindByEmailAndOrganizationID(
		ctx context.Context,
		email model.Email,
		organizationID model.OrganizationID,
	) (*model.UserProfile, error)
	SearchByName(ctx context.Context, name model.UserName) ([]*model.UserProfile, error)
	SearchByNameAndOrganizationID(
		ctx context.Context,
		name model.UserName,
		organizationID model.OrganizationID,
	) ([]*model.UserProfile, error)
}
