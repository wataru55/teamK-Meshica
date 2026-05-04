package usecase

import (
	"context"
	"errors"
	"testing"

	matchmakingv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1"
	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

func TestGetMyMatchmakingStatusSnapshotUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns current waiting status with buddy success", func(t *testing.T) {
		t.Parallel()

		buddyID := buddymodel.NewBuddyID("buddy-1")
		buddyUserID := buddymodel.NewUserID("user-2")
		useCase := NewGetMyMatchmakingStatusSnapshotUseCase(stubStatusSnapshotRepository{
			get: func(_ context.Context, userID matchmakingmodel.UserID) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error) {
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user id %q, got %q", "user-1", got)
				}
				return &matchmakingrepository.MyMatchmakingStatusSnapshot{
					MatchMakingStatus: mustNewSnapshotMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusWaiting),
					BuddyID:           &buddyID,
					BuddyUserID:       &buddyUserID,
				}, nil
			},
		})

		got, err := useCase.Execute(context.Background(), matchmakingmodel.NewUserID("user-1"))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got.Status != matchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_WAITING {
			t.Fatalf("expected status WAITING, got %v", got.Status)
		}
		if got.BuddyStatus != matchmakingv1.BuddyStatus_BUDDY_STATUS_SUCCESS {
			t.Fatalf("expected buddy status SUCCESS, got %v", got.BuddyStatus)
		}
		if got.Buddy == nil {
			t.Fatal("expected buddy response")
		}
		if got.Buddy.BuddyId != "buddy-1" {
			t.Fatalf("expected buddy id %q, got %q", "buddy-1", got.Buddy.BuddyId)
		}
		if got.Buddy.BuddyUserId != "user-2" {
			t.Fatalf("expected buddy user id %q, got %q", "user-2", got.Buddy.BuddyUserId)
		}
	})

	t.Run("returns buddy failure without buddy payload", func(t *testing.T) {
		t.Parallel()

		useCase := NewGetMyMatchmakingStatusSnapshotUseCase(stubStatusSnapshotRepository{
			get: func(context.Context, matchmakingmodel.UserID) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error) {
				return &matchmakingrepository.MyMatchmakingStatusSnapshot{
					MatchMakingStatus: mustNewSnapshotMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusNone),
					BuddyFailed:       true,
				}, nil
			},
		})

		got, err := useCase.Execute(context.Background(), matchmakingmodel.NewUserID("user-1"))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got.Status != matchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_NONE {
			t.Fatalf("expected status NONE, got %v", got.Status)
		}
		if got.BuddyStatus != matchmakingv1.BuddyStatus_BUDDY_STATUS_FAILED {
			t.Fatalf("expected buddy status FAILED, got %v", got.BuddyStatus)
		}
		if got.Buddy != nil {
			t.Fatalf("expected nil buddy, got %#v", got.Buddy)
		}
	})

	t.Run("propagates repository error", func(t *testing.T) {
		t.Parallel()

		wantErr := errors.New("repository error")
		useCase := NewGetMyMatchmakingStatusSnapshotUseCase(stubStatusSnapshotRepository{
			get: func(context.Context, matchmakingmodel.UserID) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error) {
				return nil, wantErr
			},
		})

		_, err := useCase.Execute(context.Background(), matchmakingmodel.NewUserID("user-1"))
		if !errors.Is(err, wantErr) {
			t.Fatalf("expected error %v, got %v", wantErr, err)
		}
	})
}

type stubStatusSnapshotRepository struct {
	get func(context.Context, matchmakingmodel.UserID) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error)
}

func (s stubStatusSnapshotRepository) GetMyMatchmakingStatusSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error) {
	if s.get != nil {
		return s.get(ctx, userID)
	}
	return nil, nil
}

func mustNewSnapshotMatchmakingStatus(t *testing.T, value string) matchmakingmodel.MatchMakingStatus {
	t.Helper()

	status, err := matchmakingmodel.NewMatchMakingStatus(value)
	if err != nil {
		t.Fatalf("failed to create matchmaking status: %v", err)
	}
	return status
}
