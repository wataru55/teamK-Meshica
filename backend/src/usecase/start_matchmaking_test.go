package usecase

import (
	"context"
	"testing"
	"time"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

func TestStartMatchmakingUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns active party created after request without updating waiting", func(t *testing.T) {
		t.Parallel()

		requestedAt := time.Date(2026, 4, 29, 12, 0, 0, 0, time.UTC)
		updated := false
		useCase := NewStartMatchmakingUseCase(startMatchmakingStubRepository{
			findActivePartyByUserIDSince: func(_ context.Context, userID matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error) {
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user-1, got %s", got)
				}
				if !since.Equal(requestedAt) {
					t.Fatalf("expected requestedAt %v, got %v", requestedAt, since)
				}
				partyID := matchmakingmodel.NewPartyID("party-new")
				return &partyID, nil
			},
			updateMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID, matchmakingmodel.MatchMakingStatus) error {
				updated = true
				return nil
			},
		})

		partyID, err := useCase.Execute(context.Background(), StartMatchmakingInput{
			UserID:      matchmakingmodel.NewUserID("user-1"),
			RequestedAt: requestedAt,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if partyID == nil || partyID.Value() != "party-new" {
			t.Fatalf("expected party-new, got %v", partyID)
		}
		if updated {
			t.Fatal("expected waiting update not to run")
		}
	})

	t.Run("starts waiting when no party exists after request", func(t *testing.T) {
		t.Parallel()

		requestedAt := time.Date(2026, 4, 29, 12, 0, 0, 0, time.UTC)
		updated := false
		useCase := NewStartMatchmakingUseCase(startMatchmakingStubRepository{
			findActivePartyByUserIDSince: func(_ context.Context, _ matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error) {
				if !since.Equal(requestedAt) {
					t.Fatalf("expected requestedAt %v, got %v", requestedAt, since)
				}
				return nil, nil
			},
			getMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return mustNewStartMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusNone), nil
			},
			updateMatchMakingStatusByUserID: func(_ context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error {
				updated = true
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user-1, got %s", got)
				}
				if got := status.Value(); got != matchmakingmodel.MatchMakingStatusWaiting {
					t.Fatalf("expected waiting, got %s", got)
				}
				return nil
			},
		})

		partyID, err := useCase.Execute(context.Background(), StartMatchmakingInput{
			UserID:      matchmakingmodel.NewUserID("user-1"),
			RequestedAt: requestedAt,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if partyID != nil {
			t.Fatalf("expected nil party, got %v", partyID)
		}
		if !updated {
			t.Fatal("expected waiting update to run")
		}
	})
}

func TestStartMatchmakingUseCaseWatch(t *testing.T) {
	t.Parallel()

	t.Run("returns party without updating waiting", func(t *testing.T) {
		t.Parallel()

		requestedAt := time.Date(2026, 4, 29, 12, 0, 0, 0, time.UTC)
		updated := false
		useCase := NewStartMatchmakingUseCase(startMatchmakingStubRepository{
			findActivePartyByUserIDSince: func(_ context.Context, _ matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error) {
				if !since.Equal(requestedAt) {
					t.Fatalf("expected requestedAt %v, got %v", requestedAt, since)
				}
				partyID := matchmakingmodel.NewPartyID("party-new")
				return &partyID, nil
			},
			updateMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID, matchmakingmodel.MatchMakingStatus) error {
				updated = true
				return nil
			},
		})

		result, err := useCase.Watch(context.Background(), StartMatchmakingInput{
			UserID:      matchmakingmodel.NewUserID("user-1"),
			RequestedAt: requestedAt,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if result.PartyID == nil || result.PartyID.Value() != "party-new" {
			t.Fatalf("expected party-new, got %v", result.PartyID)
		}
		if result.Canceled {
			t.Fatal("expected not canceled")
		}
		if updated {
			t.Fatal("expected waiting update not to run")
		}
	})

	t.Run("continues while user is waiting", func(t *testing.T) {
		t.Parallel()

		updated := false
		useCase := NewStartMatchmakingUseCase(startMatchmakingStubRepository{
			getMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return mustNewStartMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusWaiting), nil
			},
			updateMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID, matchmakingmodel.MatchMakingStatus) error {
				updated = true
				return nil
			},
		})

		result, err := useCase.Watch(context.Background(), StartMatchmakingInput{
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
		if updated {
			t.Fatal("expected waiting update not to run")
		}
	})

	t.Run("returns canceled when user is no longer waiting", func(t *testing.T) {
		t.Parallel()

		updated := false
		useCase := NewStartMatchmakingUseCase(startMatchmakingStubRepository{
			getMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return mustNewStartMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusNone), nil
			},
			updateMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID, matchmakingmodel.MatchMakingStatus) error {
				updated = true
				return nil
			},
		})

		result, err := useCase.Watch(context.Background(), StartMatchmakingInput{
			UserID:      matchmakingmodel.NewUserID("user-1"),
			RequestedAt: time.Date(2026, 4, 29, 12, 0, 0, 0, time.UTC),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !result.Canceled {
			t.Fatal("expected canceled")
		}
		if updated {
			t.Fatal("expected waiting update not to run")
		}
	})
}

var _ matchmakingrepository.MatchmakingRepository = startMatchmakingStubRepository{}

type startMatchmakingStubRepository struct {
	getMatchMakingStatusByUserID    func(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error)
	updateMatchMakingStatusByUserID func(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error
	findActivePartyByUserID         func(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	findActivePartyByUserIDSince    func(ctx context.Context, userID matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error)
	countWaitingUsers               func(ctx context.Context) (uint32, error)
}

func (s startMatchmakingStubRepository) GetMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
	if s.getMatchMakingStatusByUserID == nil {
		return matchmakingmodel.MatchMakingStatus{}, nil
	}
	return s.getMatchMakingStatusByUserID(ctx, userID)
}

func (s startMatchmakingStubRepository) UpdateMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error {
	if s.updateMatchMakingStatusByUserID == nil {
		return nil
	}
	return s.updateMatchMakingStatusByUserID(ctx, userID, status)
}

func (s startMatchmakingStubRepository) FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserID == nil {
		return nil, nil
	}
	return s.findActivePartyByUserID(ctx, userID)
}

func (s startMatchmakingStubRepository) FindActivePartyByUserIDSince(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserIDSince == nil {
		return nil, nil
	}
	return s.findActivePartyByUserIDSince(ctx, userID, since)
}

func (s startMatchmakingStubRepository) CountWaitingUsers(ctx context.Context) (uint32, error) {
	if s.countWaitingUsers == nil {
		return 0, nil
	}
	return s.countWaitingUsers(ctx)
}

func mustNewStartMatchmakingStatus(t *testing.T, value string) matchmakingmodel.MatchMakingStatus {
	t.Helper()
	status, err := matchmakingmodel.NewMatchMakingStatus(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return status
}
