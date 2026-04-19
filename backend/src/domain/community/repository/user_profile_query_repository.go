package repository

import "context"

import communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"

type UserProfileQueryRepository interface {
	FindByUserID(ctx context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error)
}
