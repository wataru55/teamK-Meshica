package repository

import (
	"context"

	model "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
)

type UserRepository interface {
	FindByUserID(ctx context.Context, userID model.UserID) (*model.User, error)
	FindByUserIDAndOrganizationID(
		ctx context.Context,
		userID model.UserID,
		organizationID model.OrganizationID,
	) (*model.User, error)
	Update(ctx context.Context, user *model.User) error
}
