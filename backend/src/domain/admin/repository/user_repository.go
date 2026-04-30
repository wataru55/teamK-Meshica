package repository

import (
	"context"

	model "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
)

type UserRepository interface {
	ListUsers(ctx context.Context) ([]*model.User, error)
	ListUsersByOrganizationID(ctx context.Context, organizationID model.OrganizationID) ([]*model.User, error)
	FindByUserID(ctx context.Context, userID model.UserID) (*model.User, error)
	FindByUserIDAndOrganizationID(
		ctx context.Context,
		userID model.UserID,
		organizationID model.OrganizationID,
	) (*model.User, error)
	FindByEmail(ctx context.Context, email model.Email) (*model.User, error)
	FindByEmailAndOrganizationID(
		ctx context.Context,
		email model.Email,
		organizationID model.OrganizationID,
	) (*model.User, error)
	SearchByName(ctx context.Context, name model.UserName) ([]*model.User, error)
	SearchByNameAndOrganizationID(
		ctx context.Context,
		name model.UserName,
		organizationID model.OrganizationID,
	) ([]*model.User, error)
	Update(ctx context.Context, user *model.User) error
}
