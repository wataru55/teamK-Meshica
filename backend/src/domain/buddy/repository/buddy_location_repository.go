package repository

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
)

type BuddyLocationRepository interface {
	UpdateUserLocation(ctx context.Context, userID buddymodel.UserID, latitude float64, longitude float64) error
	HasBuddyAndLocation(ctx context.Context, userID buddymodel.UserID) (bool, error)
	IsBuddyDistanceSatisfied(ctx context.Context, userID buddymodel.UserID, otherUserID buddymodel.UserID, meters float64) (*bool, error)
}
