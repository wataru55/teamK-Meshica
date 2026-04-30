package usecase

import (
	"context"
	"testing"
	"time"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

func TestCancelMatchmakingUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("updates waiting user to none", func(t *testing.T) {
		t.Parallel()

		waitingStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusWaiting)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		updated := false
		useCase := NewCancelMatchmakingUseCase(cancelMatchmakingStubRepository{
			getMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return waitingStatus, nil
			},
			updateMatchMakingStatusByUserID: func(_ context.Context, _ matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error {
				updated = true
				if status.Value() != matchmakingmodel.MatchMakingStatusNone {
					t.Fatalf("expected none, got %s", status.Value())
				}
				return nil
			},
		})

		if err := useCase.Execute(context.Background(), matchmakingmodel.NewUserID("user-1")); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !updated {
			t.Fatal("expected waiting user to be updated")
		}
	})

	t.Run("does nothing for none user", func(t *testing.T) {
		t.Parallel()

		noneStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusNone)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		updated := false
		useCase := NewCancelMatchmakingUseCase(cancelMatchmakingStubRepository{
			getMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return noneStatus, nil
			},
			updateMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID, matchmakingmodel.MatchMakingStatus) error {
				updated = true
				return nil
			},
		})

		if err := useCase.Execute(context.Background(), matchmakingmodel.NewUserID("user-1")); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if updated {
			t.Fatal("expected none user to be no-op")
		}
	})

	t.Run("does nothing for matched user", func(t *testing.T) {
		t.Parallel()

		matchedStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusMatched)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		updated := false
		useCase := NewCancelMatchmakingUseCase(cancelMatchmakingStubRepository{
			getMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return matchedStatus, nil
			},
			updateMatchMakingStatusByUserID: func(context.Context, matchmakingmodel.UserID, matchmakingmodel.MatchMakingStatus) error {
				updated = true
				return nil
			},
		})

		if err := useCase.Execute(context.Background(), matchmakingmodel.NewUserID("user-1")); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if updated {
			t.Fatal("expected matched user to be no-op")
		}
	})
}

var _ matchmakingrepository.MatchmakingRepository = cancelMatchmakingStubRepository{}

type cancelMatchmakingStubRepository struct {
	getMatchMakingStatusByUserID    func(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error)
	updateMatchMakingStatusByUserID func(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error
	findActivePartyByUserID         func(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	findActivePartyByUserIDSince    func(ctx context.Context, userID matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error)
	countWaitingUsers               func(ctx context.Context) (uint32, error)
}

func (s cancelMatchmakingStubRepository) GetMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
	if s.getMatchMakingStatusByUserID == nil {
		return matchmakingmodel.MatchMakingStatus{}, nil
	}
	return s.getMatchMakingStatusByUserID(ctx, userID)
}

func (s cancelMatchmakingStubRepository) UpdateMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error {
	if s.updateMatchMakingStatusByUserID == nil {
		return nil
	}
	return s.updateMatchMakingStatusByUserID(ctx, userID, status)
}

func (s cancelMatchmakingStubRepository) FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserID == nil {
		return nil, nil
	}
	return s.findActivePartyByUserID(ctx, userID)
}

func (s cancelMatchmakingStubRepository) FindActivePartyByUserIDSince(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserIDSince == nil {
		return nil, nil
	}
	return s.findActivePartyByUserIDSince(ctx, userID, since)
}

func (s cancelMatchmakingStubRepository) CountWaitingUsers(ctx context.Context) (uint32, error) {
	if s.countWaitingUsers == nil {
		return 0, nil
	}
	return s.countWaitingUsers(ctx)
}
