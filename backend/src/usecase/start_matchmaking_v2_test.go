package usecase

import (
	"context"
	"testing"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
)

func TestStartMatchmakingV2UseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns active party without starting waiting", func(t *testing.T) {
		t.Parallel()

		started := false
		useCase := NewStartMatchmakingV2UseCase(startMatchmakingV2StubRepository{
			findActivePartyByUserID: func(context.Context, matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error) {
				partyID := matchmakingmodel.NewPartyID("party-1")
				return &partyID, nil
			},
			startWaitingWithBuddyByUserID: func(context.Context, matchmakingmodel.UserID) error {
				started = true
				return nil
			},
		})

		partyID, err := useCase.Execute(context.Background(), matchmakingmodel.NewUserID("user-1"))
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

		started := false
		useCase := NewStartMatchmakingV2UseCase(startMatchmakingV2StubRepository{
			startWaitingWithBuddyByUserID: func(_ context.Context, userID matchmakingmodel.UserID) error {
				started = true
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user-1, got %s", got)
				}
				return nil
			},
		})

		partyID, err := useCase.Execute(context.Background(), matchmakingmodel.NewUserID("user-1"))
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
}

var _ StartMatchmakingV2Repository = startMatchmakingV2StubRepository{}

type startMatchmakingV2StubRepository struct {
	findActivePartyByUserID       func(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	startWaitingWithBuddyByUserID func(ctx context.Context, userID matchmakingmodel.UserID) error
}

func (s startMatchmakingV2StubRepository) FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserID == nil {
		return nil, nil
	}
	return s.findActivePartyByUserID(ctx, userID)
}

func (s startMatchmakingV2StubRepository) StartWaitingWithBuddyByUserID(ctx context.Context, userID matchmakingmodel.UserID) error {
	if s.startWaitingWithBuddyByUserID == nil {
		return nil
	}
	return s.startWaitingWithBuddyByUserID(ctx, userID)
}
