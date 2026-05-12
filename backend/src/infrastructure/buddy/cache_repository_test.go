package buddy

import (
	"context"
	"reflect"
	"testing"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
)

func TestCachedStatusBuddyRepositoryCreateRefreshesBuddyUsers(t *testing.T) {
	t.Parallel()

	buddy := mustNewInfraBuddy(t, "buddy-1", "user-1", "user-2")
	refresher := &stubMatchmakingStatusSnapshotRefresher{}
	repository := NewCachedStatusBuddyRepository(stubInfraBuddyRepository{
		create: func(_ context.Context, got *buddymodel.Buddy) error {
			if got.ID().Value() != "buddy-1" {
				t.Fatalf("expected buddy id %q, got %q", "buddy-1", got.ID().Value())
			}
			return nil
		},
	}, refresher)

	if err := repository.Create(context.Background(), buddy); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	assertRefreshedUserIDs(t, refresher, []string{"user-1", "user-2"})
}

func TestCachedStatusBuddyRepositoryDeleteRefreshesDeletedBuddyUsers(t *testing.T) {
	t.Parallel()

	buddy := mustNewInfraBuddy(t, "buddy-1", "user-1", "user-2")
	refresher := &stubMatchmakingStatusSnapshotRefresher{}
	deleted := false
	repository := NewCachedStatusBuddyRepository(stubInfraBuddyRepository{
		findByID: func(_ context.Context, id buddymodel.BuddyID) (*buddymodel.Buddy, error) {
			if id.Value() != "buddy-1" {
				t.Fatalf("expected buddy id %q, got %q", "buddy-1", id.Value())
			}
			return buddy, nil
		},
		delete: func(_ context.Context, id buddymodel.BuddyID) error {
			deleted = true
			if id.Value() != "buddy-1" {
				t.Fatalf("expected deleted buddy id %q, got %q", "buddy-1", id.Value())
			}
			return nil
		},
	}, refresher)

	if err := repository.Delete(context.Background(), buddymodel.NewBuddyID("buddy-1")); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if !deleted {
		t.Fatal("expected origin delete to be called")
	}

	assertRefreshedUserIDs(t, refresher, []string{"user-1", "user-2"})
}

func TestCachedStatusBuddyStatusFailureRepositoryUpsertRefreshesFailureUser(t *testing.T) {
	t.Parallel()

	refresher := &stubMatchmakingStatusSnapshotRefresher{}
	repository := NewCachedStatusBuddyStatusFailureRepository(stubInfraBuddyStatusFailureRepository{
		upsert: func(_ context.Context, failure *buddymodel.BuddyStatusFailure) error {
			if failure.UserID().Value() != "user-1" {
				t.Fatalf("expected failure user id %q, got %q", "user-1", failure.UserID().Value())
			}
			return nil
		},
	}, refresher)

	failure := buddymodel.NewBuddyStatusFailure(buddymodel.NewUserID("user-1"), nil)
	if err := repository.Upsert(context.Background(), failure); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	assertRefreshedUserIDs(t, refresher, []string{"user-1"})
}

func TestCachedStatusBuddyStatusFailureRepositoryClearRefreshesUser(t *testing.T) {
	t.Parallel()

	refresher := &stubMatchmakingStatusSnapshotRefresher{}
	cleared := false
	repository := NewCachedStatusBuddyStatusFailureRepository(stubInfraBuddyStatusFailureRepository{
		clearByUserID: func(_ context.Context, userID buddymodel.UserID) error {
			cleared = true
			if userID.Value() != "user-1" {
				t.Fatalf("expected clear user id %q, got %q", "user-1", userID.Value())
			}
			return nil
		},
	}, refresher)

	if err := repository.ClearByUserID(context.Background(), buddymodel.NewUserID("user-1")); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if !cleared {
		t.Fatal("expected origin clear to be called")
	}

	assertRefreshedUserIDs(t, refresher, []string{"user-1"})
}

type stubMatchmakingStatusSnapshotRefresher struct {
	userIDs []string
}

func (s *stubMatchmakingStatusSnapshotRefresher) RefreshUserStatusSnapshot(
	_ context.Context,
	userID matchmakingmodel.UserID,
) {
	s.userIDs = append(s.userIDs, userID.Value())
}

type stubInfraBuddyRepository struct {
	findByID     func(context.Context, buddymodel.BuddyID) (*buddymodel.Buddy, error)
	findByUserID func(context.Context, buddymodel.UserID) (*buddymodel.Buddy, error)
	create       func(context.Context, *buddymodel.Buddy) error
	delete       func(context.Context, buddymodel.BuddyID) error
}

func (s stubInfraBuddyRepository) FindByID(ctx context.Context, id buddymodel.BuddyID) (*buddymodel.Buddy, error) {
	if s.findByID == nil {
		return nil, nil
	}
	return s.findByID(ctx, id)
}

func (s stubInfraBuddyRepository) FindByUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.Buddy, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func (s stubInfraBuddyRepository) Create(ctx context.Context, buddy *buddymodel.Buddy) error {
	if s.create == nil {
		return nil
	}
	return s.create(ctx, buddy)
}

func (s stubInfraBuddyRepository) Delete(ctx context.Context, id buddymodel.BuddyID) error {
	if s.delete == nil {
		return nil
	}
	return s.delete(ctx, id)
}

type stubInfraBuddyStatusFailureRepository struct {
	upsert        func(context.Context, *buddymodel.BuddyStatusFailure) error
	findByUserID  func(context.Context, buddymodel.UserID) (*buddymodel.BuddyStatusFailure, error)
	clearByUserID func(context.Context, buddymodel.UserID) error
}

func (s stubInfraBuddyStatusFailureRepository) Upsert(
	ctx context.Context,
	failure *buddymodel.BuddyStatusFailure,
) error {
	if s.upsert == nil {
		return nil
	}
	return s.upsert(ctx, failure)
}

func (s stubInfraBuddyStatusFailureRepository) FindByUserID(
	ctx context.Context,
	userID buddymodel.UserID,
) (*buddymodel.BuddyStatusFailure, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func (s stubInfraBuddyStatusFailureRepository) ClearByUserID(ctx context.Context, userID buddymodel.UserID) error {
	if s.clearByUserID == nil {
		return nil
	}
	return s.clearByUserID(ctx, userID)
}

func mustNewInfraBuddy(t *testing.T, buddyID string, userID1 string, userID2 string) *buddymodel.Buddy {
	t.Helper()

	buddy, err := buddymodel.NewBuddy(
		buddymodel.NewBuddyID(buddyID),
		[]buddymodel.UserID{
			buddymodel.NewUserID(userID1),
			buddymodel.NewUserID(userID2),
		},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return buddy
}

func assertRefreshedUserIDs(
	t *testing.T,
	refresher *stubMatchmakingStatusSnapshotRefresher,
	want []string,
) {
	t.Helper()
	if !reflect.DeepEqual(refresher.userIDs, want) {
		t.Fatalf("expected refreshed user ids %v, got %v", want, refresher.userIDs)
	}
}
