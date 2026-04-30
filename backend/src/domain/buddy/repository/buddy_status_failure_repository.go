package repository

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
)

type BuddyStatusFailureRepository interface {
	Upsert(ctx context.Context, failure *buddymodel.BuddyStatusFailure) error
	FindByUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.BuddyStatusFailure, error)
	ClearByUserID(ctx context.Context, userID buddymodel.UserID) error
}
