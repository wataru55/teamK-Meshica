package usecase

import (
	"context"
	"errors"
	"testing"
	"time"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

func TestGetWaitingUserCountUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns waiting user count from repository", func(t *testing.T) {
		t.Parallel()

		countedAt := time.Date(2026, 4, 23, 16, 0, 0, 0, time.UTC)
		useCase := newGetWaitingUserCountUseCase(waitingUserCountStubRepository{
			countWaitingUsers: func(context.Context) (uint32, error) {
				return 248, nil
			},
		}, func() time.Time { return countedAt })

		got, err := useCase.Execute(context.Background(), GetWaitingUserCountInput{
			Latitude:  35.681236,
			Longitude: 139.767125,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got.Count != 248 {
			t.Fatalf("expected 248, got %d", got.Count)
		}
		if !got.CountedAt.Equal(countedAt) {
			t.Fatalf("expected countedAt %v, got %v", countedAt, got.CountedAt)
		}
	})

	t.Run("returns repository error", func(t *testing.T) {
		t.Parallel()

		expectedErr := errors.New("count waiting users failed")
		useCase := newGetWaitingUserCountUseCase(waitingUserCountStubRepository{
			countWaitingUsers: func(context.Context) (uint32, error) {
				return 0, expectedErr
			},
		}, time.Now)

		_, err := useCase.Execute(context.Background(), GetWaitingUserCountInput{})
		if !errors.Is(err, expectedErr) {
			t.Fatalf("expected %v, got %v", expectedErr, err)
		}
	})
}

var _ matchmakingrepository.MatchmakingRepository = waitingUserCountStubRepository{}

type waitingUserCountStubRepository struct {
	getMatchMakingStatusByUserID    func(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error)
	updateMatchMakingStatusByUserID func(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error
	findActivePartyByUserID         func(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	findActivePartyByUserIDSince    func(ctx context.Context, userID matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error)
	countWaitingUsers               func(ctx context.Context) (uint32, error)
}

func (s waitingUserCountStubRepository) GetMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
	if s.getMatchMakingStatusByUserID == nil {
		return matchmakingmodel.MatchMakingStatus{}, nil
	}
	return s.getMatchMakingStatusByUserID(ctx, userID)
}

func (s waitingUserCountStubRepository) UpdateMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error {
	if s.updateMatchMakingStatusByUserID == nil {
		return nil
	}
	return s.updateMatchMakingStatusByUserID(ctx, userID, status)
}

func (s waitingUserCountStubRepository) FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserID == nil {
		return nil, nil
	}
	return s.findActivePartyByUserID(ctx, userID)
}

func (s waitingUserCountStubRepository) FindActivePartyByUserIDSince(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserIDSince == nil {
		return nil, nil
	}
	return s.findActivePartyByUserIDSince(ctx, userID, since)
}

func (s waitingUserCountStubRepository) CountWaitingUsers(ctx context.Context) (uint32, error) {
	if s.countWaitingUsers == nil {
		return 0, nil
	}
	return s.countWaitingUsers(ctx)
}
