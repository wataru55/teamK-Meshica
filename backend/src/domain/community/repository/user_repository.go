package repository

import "context"

import communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"

type UserRepository interface {
	FindByID(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error)
	Save(ctx context.Context, user *communitymodel.User) error
}
