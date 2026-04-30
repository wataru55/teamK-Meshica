package repository

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
)

type BuddyInviteRepository interface {
	FindByCode(ctx context.Context, code string) (*buddymodel.BuddyInvite, error)
	FindReusableByOwnerUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.BuddyInvite, error)
	Create(ctx context.Context, invite *buddymodel.BuddyInvite) error
	Consume(ctx context.Context, inviteID buddymodel.BuddyInviteID) error
}
