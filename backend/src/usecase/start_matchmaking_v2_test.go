package usecase

import (
	"context"
	"testing"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

func TestStartMatchmakingV2UseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns active party without starting waiting", func(t *testing.T) {
		t.Parallel()

		requestedAt := time.Date(2026, 4, 29, 12, 0, 0, 0, time.UTC)
		started := false
		useCase := NewStartMatchmakingV2UseCase(startMatchmakingV2StubRepository{
			findActivePartyByUserIDSince: func(_ context.Context, _ matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error) {
				if !since.Equal(requestedAt) {
					t.Fatalf("expected requestedAt %v, got %v", requestedAt, since)
				}
				partyID := matchmakingmodel.NewPartyID("party-1")
				return &partyID, nil
			},
			startWaitingWithBuddyByUserID: func(context.Context, matchmakingmodel.UserID) error {
				started = true
				return nil
			},
		}, startMatchmakingV2StubRepository{}, stubBuddyLocationRepository{})

		partyID, err := useCase.Execute(context.Background(), StartMatchmakingV2Input{
			UserID:      matchmakingmodel.NewUserID("user-1"),
			RequestedAt: requestedAt,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if partyID == nil || partyID.Value() != "party-1" {
			t.Fatalf("expected party-1, got %v", partyID)
		}
		if started {
			t.Fatal("expected waiting update not to run")
		}
	})

	t.Run("starts waiting with buddy when no active party exists", func(t *testing.T) {
		t.Parallel()

		requestedAt := time.Date(2026, 4, 29, 12, 0, 0, 0, time.UTC)
		started := false
		useCase := NewStartMatchmakingV2UseCase(startMatchmakingV2StubRepository{
			findActivePartyByUserIDSince: func(_ context.Context, _ matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error) {
				if !since.Equal(requestedAt) {
					t.Fatalf("expected requestedAt %v, got %v", requestedAt, since)
				}
				return nil, nil
			},
			startWaitingWithBuddyByUserID: func(_ context.Context, userID matchmakingmodel.UserID) error {
				started = true
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user-1, got %s", got)
				}
				return nil
			},
		}, startMatchmakingV2StubRepository{}, stubBuddyLocationRepository{})

		partyID, err := useCase.Execute(context.Background(), StartMatchmakingV2Input{
			UserID:      matchmakingmodel.NewUserID("user-1"),
			RequestedAt: requestedAt,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if partyID != nil {
			t.Fatalf("expected nil party, got %v", partyID)
		}
		if !started {
			t.Fatal("expected waiting update to run")
		}
	})
	t.Run("updates request location when no buddy location exists", func(t *testing.T) {
		t.Parallel()

		locationUpdated := false
		useCase := NewStartMatchmakingV2UseCase(startMatchmakingV2StubRepository{}, startMatchmakingV2StubRepository{}, stubBuddyLocationRepository{
			updateUserLocation: func(_ context.Context, userID buddymodel.UserID, latitude float64, longitude float64) error {
				locationUpdated = true
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user-1, got %s", got)
				}
				if latitude != 35.0 || longitude != 139.0 {
					t.Fatalf("expected location (%v, %v), got (%v, %v)", 35.0, 139.0, latitude, longitude)
				}
				return nil
			},
		})

		_, err := useCase.Execute(context.Background(), StartMatchmakingV2Input{
			UserID:    matchmakingmodel.NewUserID("user-1"),
			Latitude:  35.0,
			Longitude: 139.0,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !locationUpdated {
			t.Fatal("expected location to be updated")
		}
	})

	t.Run("discards request location when buddy location already exists", func(t *testing.T) {
		t.Parallel()

		locationUpdated := false
		useCase := NewStartMatchmakingV2UseCase(startMatchmakingV2StubRepository{}, startMatchmakingV2StubRepository{}, stubBuddyLocationRepository{
			hasBuddyAndLocation: func(context.Context, buddymodel.UserID) (bool, error) {
				return true, nil
			},
			updateUserLocation: func(context.Context, buddymodel.UserID, float64, float64) error {
				locationUpdated = true
				return nil
			},
		})

		_, err := useCase.Execute(context.Background(), StartMatchmakingV2Input{
			UserID:    matchmakingmodel.NewUserID("user-1"),
			Latitude:  35.0,
			Longitude: 139.0,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if locationUpdated {
			t.Fatal("expected request location to be discarded")
		}
	})
}

func TestStartMatchmakingV2UseCaseWatch(t *testing.T) {
	t.Parallel()

	t.Run("returns party without starting waiting", func(t *testing.T) {
		t.Parallel()

		requestedAt := time.Date(2026, 4, 29, 12, 0, 0, 0, time.UTC)
		started := false
		useCase := NewStartMatchmakingV2UseCase(startMatchmakingV2StubRepository{
			startWaitingWithBuddyByUserID: func(context.Context, matchmakingmodel.UserID) error {
				started = true
				return nil
			},
		}, startMatchmakingV2StubRepository{
			getStartMatchmakingV2WatchSnapshot: func(_ context.Context, _ matchmakingmodel.UserID, since time.Time) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error) {
				if !since.Equal(requestedAt) {
					t.Fatalf("expected requestedAt %v, got %v", requestedAt, since)
				}
				partyID := matchmakingmodel.NewPartyID("party-1")
				return matchmakingrepository.StartMatchmakingV2WatchSnapshot{
					PartyID:           &partyID,
					MatchMakingStatus: mustNewStartMatchmakingV2Status(t, matchmakingmodel.MatchMakingStatusWaiting),
				}, nil
			},
		}, stubBuddyLocationRepository{})

		result, err := useCase.Watch(context.Background(), StartMatchmakingV2Input{
			UserID:      matchmakingmodel.NewUserID("user-1"),
			RequestedAt: requestedAt,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if result.PartyID == nil || result.PartyID.Value() != "party-1" {
			t.Fatalf("expected party-1, got %v", result.PartyID)
		}
		if result.Canceled {
			t.Fatal("expected not canceled")
		}
		if started {
			t.Fatal("expected waiting update not to run")
		}
	})

	t.Run("continues while user is waiting", func(t *testing.T) {
		t.Parallel()

		started := false
		useCase := NewStartMatchmakingV2UseCase(startMatchmakingV2StubRepository{
			startWaitingWithBuddyByUserID: func(context.Context, matchmakingmodel.UserID) error {
				started = true
				return nil
			},
		}, startMatchmakingV2StubRepository{
			getStartMatchmakingV2WatchSnapshot: func(context.Context, matchmakingmodel.UserID, time.Time) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error) {
				return matchmakingrepository.StartMatchmakingV2WatchSnapshot{
					MatchMakingStatus: mustNewStartMatchmakingV2Status(t, matchmakingmodel.MatchMakingStatusWaiting),
				}, nil
			},
		}, stubBuddyLocationRepository{})

		result, err := useCase.Watch(context.Background(), StartMatchmakingV2Input{
			UserID:      matchmakingmodel.NewUserID("user-1"),
			RequestedAt: time.Date(2026, 4, 29, 12, 0, 0, 0, time.UTC),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if result.PartyID != nil {
			t.Fatalf("expected nil party, got %v", result.PartyID)
		}
		if result.Canceled {
			t.Fatal("expected not canceled")
		}
		if started {
			t.Fatal("expected waiting update not to run")
		}
	})

	t.Run("returns canceled when user is no longer waiting", func(t *testing.T) {
		t.Parallel()

		started := false
		useCase := NewStartMatchmakingV2UseCase(startMatchmakingV2StubRepository{
			startWaitingWithBuddyByUserID: func(context.Context, matchmakingmodel.UserID) error {
				started = true
				return nil
			},
		}, startMatchmakingV2StubRepository{
			getStartMatchmakingV2WatchSnapshot: func(context.Context, matchmakingmodel.UserID, time.Time) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error) {
				return matchmakingrepository.StartMatchmakingV2WatchSnapshot{
					MatchMakingStatus: mustNewStartMatchmakingV2Status(t, matchmakingmodel.MatchMakingStatusNone),
				}, nil
			},
		}, stubBuddyLocationRepository{})

		result, err := useCase.Watch(context.Background(), StartMatchmakingV2Input{
			UserID:      matchmakingmodel.NewUserID("user-1"),
			RequestedAt: time.Date(2026, 4, 29, 12, 0, 0, 0, time.UTC),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !result.Canceled {
			t.Fatal("expected canceled")
		}
		if started {
			t.Fatal("expected waiting update not to run")
		}
	})
}

var _ StartMatchmakingV2Repository = startMatchmakingV2StubRepository{}
var _ matchmakingrepository.StartMatchmakingV2WatchQueryRepository = startMatchmakingV2StubRepository{}

type startMatchmakingV2StubRepository struct {
	findActivePartyByUserIDSince       func(ctx context.Context, userID matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error)
	getMatchMakingStatusByUserID       func(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error)
	startWaitingWithBuddyByUserID      func(ctx context.Context, userID matchmakingmodel.UserID) error
	getStartMatchmakingV2WatchSnapshot func(ctx context.Context, userID matchmakingmodel.UserID, since time.Time) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error)
}

func (s startMatchmakingV2StubRepository) FindActivePartyByUserIDSince(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserIDSince == nil {
		return nil, nil
	}
	return s.findActivePartyByUserIDSince(ctx, userID, since)
}

func (s startMatchmakingV2StubRepository) GetMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
	if s.getMatchMakingStatusByUserID == nil {
		return matchmakingmodel.MatchMakingStatus{}, nil
	}
	return s.getMatchMakingStatusByUserID(ctx, userID)
}

func (s startMatchmakingV2StubRepository) StartWaitingWithBuddyByUserID(ctx context.Context, userID matchmakingmodel.UserID) error {
	if s.startWaitingWithBuddyByUserID == nil {
		return nil
	}
	return s.startWaitingWithBuddyByUserID(ctx, userID)
}

func (s startMatchmakingV2StubRepository) GetStartMatchmakingV2WatchSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error) {
	if s.getStartMatchmakingV2WatchSnapshot == nil {
		status, _ := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusWaiting)
		return matchmakingrepository.StartMatchmakingV2WatchSnapshot{
			MatchMakingStatus: status,
		}, nil
	}
	return s.getStartMatchmakingV2WatchSnapshot(ctx, userID, since)
}

func mustNewStartMatchmakingV2Status(t *testing.T, value string) matchmakingmodel.MatchMakingStatus {
	t.Helper()
	status, err := matchmakingmodel.NewMatchMakingStatus(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return status
}
