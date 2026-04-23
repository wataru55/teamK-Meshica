package repository

import "context"

import buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"

type BuddyRepository interface {
	FindByID(ctx context.Context, id buddymodel.BuddyID) (*buddymodel.Buddy, error)
	FindByUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.Buddy, error)
	Create(ctx context.Context, buddy *buddymodel.Buddy) error
	Delete(ctx context.Context, id buddymodel.BuddyID) error
}
