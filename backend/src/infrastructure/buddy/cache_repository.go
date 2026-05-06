package buddy

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
)

type MatchmakingStatusSnapshotRefresher interface {
	RefreshUserStatusSnapshot(ctx context.Context, userID matchmakingmodel.UserID)
}

type CachedStatusBuddyRepository struct {
	origin    buddyrepository.BuddyRepository
	refresher MatchmakingStatusSnapshotRefresher
}

func NewCachedStatusBuddyRepository(
	origin buddyrepository.BuddyRepository,
	refresher MatchmakingStatusSnapshotRefresher,
) *CachedStatusBuddyRepository {
	return &CachedStatusBuddyRepository{
		origin:    origin,
		refresher: refresher,
	}
}

var _ buddyrepository.BuddyRepository = (*CachedStatusBuddyRepository)(nil)

func (r *CachedStatusBuddyRepository) FindByID(ctx context.Context, id buddymodel.BuddyID) (*buddymodel.Buddy, error) {
	return r.origin.FindByID(ctx, id)
}

func (r *CachedStatusBuddyRepository) FindByUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.Buddy, error) {
	return r.origin.FindByUserID(ctx, userID)
}

func (r *CachedStatusBuddyRepository) Create(ctx context.Context, buddy *buddymodel.Buddy) error {
	if err := r.origin.Create(ctx, buddy); err != nil {
		return err
	}
	r.refreshBuddyUsers(ctx, buddy)
	return nil
}

func (r *CachedStatusBuddyRepository) Delete(ctx context.Context, id buddymodel.BuddyID) error {
	buddy, err := r.origin.FindByID(ctx, id)
	if err != nil {
		return err
	}
	if err := r.origin.Delete(ctx, id); err != nil {
		return err
	}
	r.refreshBuddyUsers(ctx, buddy)
	return nil
}

func (r *CachedStatusBuddyRepository) refreshBuddyUsers(ctx context.Context, buddy *buddymodel.Buddy) {
	if buddy == nil {
		return
	}
	for _, userID := range buddy.UserIDs() {
		r.refresher.RefreshUserStatusSnapshot(ctx, matchmakingmodel.NewUserID(userID.Value()))
	}
}

type CachedStatusBuddyStatusFailureRepository struct {
	origin    buddyrepository.BuddyStatusFailureRepository
	refresher MatchmakingStatusSnapshotRefresher
}

func NewCachedStatusBuddyStatusFailureRepository(
	origin buddyrepository.BuddyStatusFailureRepository,
	refresher MatchmakingStatusSnapshotRefresher,
) *CachedStatusBuddyStatusFailureRepository {
	return &CachedStatusBuddyStatusFailureRepository{
		origin:    origin,
		refresher: refresher,
	}
}

var _ buddyrepository.BuddyStatusFailureRepository = (*CachedStatusBuddyStatusFailureRepository)(nil)

func (r *CachedStatusBuddyStatusFailureRepository) Upsert(
	ctx context.Context,
	failure *buddymodel.BuddyStatusFailure,
) error {
	if err := r.origin.Upsert(ctx, failure); err != nil {
		return err
	}
	if failure != nil {
		r.refresher.RefreshUserStatusSnapshot(ctx, matchmakingmodel.NewUserID(failure.UserID().Value()))
	}
	return nil
}

func (r *CachedStatusBuddyStatusFailureRepository) FindByUserID(
	ctx context.Context,
	userID buddymodel.UserID,
) (*buddymodel.BuddyStatusFailure, error) {
	return r.origin.FindByUserID(ctx, userID)
}

func (r *CachedStatusBuddyStatusFailureRepository) ClearByUserID(ctx context.Context, userID buddymodel.UserID) error {
	if err := r.origin.ClearByUserID(ctx, userID); err != nil {
		return err
	}
	r.refresher.RefreshUserStatusSnapshot(ctx, matchmakingmodel.NewUserID(userID.Value()))
	return nil
}
