package matchmaking

import (
	"context"
	"log/slog"
	"reflect"
	"testing"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

func TestCachedMatchmakingRepositoryStartWaitingWithBuddyRefreshesBuddyUsers(t *testing.T) {
	t.Parallel()

	waitingStatus := mustNewCacheTestMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusWaiting)
	origin := &stubCachedMatchmakingOrigin{
		startWaitingWithBuddyByUserID: func(_ context.Context, userID matchmakingmodel.UserID) error {
			if userID.Value() != "user-a" {
				t.Fatalf("expected start waiting user id %q, got %q", "user-a", userID.Value())
			}
			return nil
		},
		getMyMatchmakingStatusSnapshot: func(_ context.Context, userID matchmakingmodel.UserID) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error) {
			switch userID.Value() {
			case "user-a":
				return newCacheTestStatusSnapshot(waitingStatus, "buddy-1", "user-b"), nil
			case "user-b":
				return newCacheTestStatusSnapshot(waitingStatus, "buddy-1", "user-a"), nil
			default:
				t.Fatalf("unexpected status refresh user id %q", userID.Value())
				return nil, nil
			}
		},
		getStartMatchmakingV2WatchSnapshot: func(_ context.Context, userID matchmakingmodel.UserID, _ time.Time) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error) {
			switch userID.Value() {
			case "user-a", "user-b":
				return matchmakingrepository.StartMatchmakingV2WatchSnapshot{MatchMakingStatus: waitingStatus}, nil
			default:
				t.Fatalf("unexpected watch refresh user id %q", userID.Value())
				return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, nil
			}
		},
	}
	cache := &stubMatchmakingCacheStore{}
	repository := &CachedMatchmakingRepository{
		origin: origin,
		cache:  cache,
		logger: slog.Default(),
	}

	if err := repository.StartWaitingWithBuddyByUserID(context.Background(), matchmakingmodel.NewUserID("user-a")); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	assertCacheTestUserIDs(t, cache.statusDeletes, []string{"user-a", "user-b"})
	assertCacheTestUserIDs(t, cache.statusSets, []string{"user-a", "user-b"})
	assertCacheTestUserIDs(t, cache.watchDeletes, []string{"user-a", "user-b"})
	assertCacheTestUserIDs(t, cache.watchSets, []string{"user-a", "user-b"})
}

func TestCachedMatchmakingRepositoryStartWaitingWithoutBuddyRefreshesRequester(t *testing.T) {
	t.Parallel()

	waitingStatus := mustNewCacheTestMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusWaiting)
	origin := &stubCachedMatchmakingOrigin{
		startWaitingWithBuddyByUserID: func(_ context.Context, userID matchmakingmodel.UserID) error {
			if userID.Value() != "user-a" {
				t.Fatalf("expected start waiting user id %q, got %q", "user-a", userID.Value())
			}
			return nil
		},
		getMyMatchmakingStatusSnapshot: func(_ context.Context, userID matchmakingmodel.UserID) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error) {
			if userID.Value() != "user-a" {
				t.Fatalf("unexpected status refresh user id %q", userID.Value())
			}
			return newCacheTestStatusSnapshot(waitingStatus, "", ""), nil
		},
		getStartMatchmakingV2WatchSnapshot: func(_ context.Context, userID matchmakingmodel.UserID, _ time.Time) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error) {
			if userID.Value() != "user-a" {
				t.Fatalf("unexpected watch refresh user id %q", userID.Value())
			}
			return matchmakingrepository.StartMatchmakingV2WatchSnapshot{MatchMakingStatus: waitingStatus}, nil
		},
	}
	cache := &stubMatchmakingCacheStore{}
	repository := &CachedMatchmakingRepository{
		origin: origin,
		cache:  cache,
		logger: slog.Default(),
	}

	if err := repository.StartWaitingWithBuddyByUserID(context.Background(), matchmakingmodel.NewUserID("user-a")); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	assertCacheTestUserIDs(t, cache.statusDeletes, []string{"user-a"})
	assertCacheTestUserIDs(t, cache.statusSets, []string{"user-a"})
	assertCacheTestUserIDs(t, cache.watchDeletes, []string{"user-a"})
	assertCacheTestUserIDs(t, cache.watchSets, []string{"user-a"})
}

type stubCachedMatchmakingOrigin struct {
	getMatchMakingStatusByUserID       func(context.Context, matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error)
	getMyMatchmakingStatusSnapshot     func(context.Context, matchmakingmodel.UserID) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error)
	getStartMatchmakingV2WatchSnapshot func(context.Context, matchmakingmodel.UserID, time.Time) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error)
	updateMatchMakingStatusByUserID    func(context.Context, matchmakingmodel.UserID, matchmakingmodel.MatchMakingStatus) error
	startWaitingWithBuddyByUserID      func(context.Context, matchmakingmodel.UserID) error
	findActivePartyByUserID            func(context.Context, matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	findActivePartyByUserIDSince       func(context.Context, matchmakingmodel.UserID, time.Time) (*matchmakingmodel.PartyID, error)
	countWaitingUsers                  func(context.Context) (uint32, error)
}

var _ cachedMatchmakingOrigin = (*stubCachedMatchmakingOrigin)(nil)

func (s *stubCachedMatchmakingOrigin) GetMatchMakingStatusByUserID(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (matchmakingmodel.MatchMakingStatus, error) {
	if s.getMatchMakingStatusByUserID == nil {
		return matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusNone)
	}
	return s.getMatchMakingStatusByUserID(ctx, userID)
}

func (s *stubCachedMatchmakingOrigin) GetMyMatchmakingStatusSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error) {
	return s.getMyMatchmakingStatusSnapshot(ctx, userID)
}

func (s *stubCachedMatchmakingOrigin) GetStartMatchmakingV2WatchSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error) {
	return s.getStartMatchmakingV2WatchSnapshot(ctx, userID, since)
}

func (s *stubCachedMatchmakingOrigin) UpdateMatchMakingStatusByUserID(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	status matchmakingmodel.MatchMakingStatus,
) error {
	if s.updateMatchMakingStatusByUserID == nil {
		return nil
	}
	return s.updateMatchMakingStatusByUserID(ctx, userID, status)
}

func (s *stubCachedMatchmakingOrigin) StartWaitingWithBuddyByUserID(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) error {
	return s.startWaitingWithBuddyByUserID(ctx, userID)
}

func (s *stubCachedMatchmakingOrigin) FindActivePartyByUserID(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserID == nil {
		return nil, nil
	}
	return s.findActivePartyByUserID(ctx, userID)
}

func (s *stubCachedMatchmakingOrigin) FindActivePartyByUserIDSince(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserIDSince == nil {
		return nil, nil
	}
	return s.findActivePartyByUserIDSince(ctx, userID, since)
}

func (s *stubCachedMatchmakingOrigin) CountWaitingUsers(ctx context.Context) (uint32, error) {
	if s.countWaitingUsers == nil {
		return 0, nil
	}
	return s.countWaitingUsers(ctx)
}

type stubMatchmakingCacheStore struct {
	statusDeletes []string
	statusSets    []string
	watchDeletes  []string
	watchSets     []string
	userDeletes   []string
}

var _ matchmakingCacheStore = (*stubMatchmakingCacheStore)(nil)

func (s *stubMatchmakingCacheStore) getStatusSnapshot(
	context.Context,
	matchmakingmodel.UserID,
) (*matchmakingrepository.MyMatchmakingStatusSnapshot, bool) {
	return nil, false
}

func (s *stubMatchmakingCacheStore) setStatusSnapshot(
	_ context.Context,
	userID matchmakingmodel.UserID,
	_ *matchmakingrepository.MyMatchmakingStatusSnapshot,
) {
	s.statusSets = append(s.statusSets, userID.Value())
}

func (s *stubMatchmakingCacheStore) getWatchSnapshot(
	context.Context,
	matchmakingmodel.UserID,
	time.Time,
) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, bool) {
	return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, false
}

func (s *stubMatchmakingCacheStore) setWatchSnapshot(
	_ context.Context,
	userID matchmakingmodel.UserID,
	_ matchmakingrepository.StartMatchmakingV2WatchSnapshot,
) {
	s.watchSets = append(s.watchSets, userID.Value())
}

func (s *stubMatchmakingCacheStore) deleteUserCaches(_ context.Context, userID matchmakingmodel.UserID) {
	s.userDeletes = append(s.userDeletes, userID.Value())
}

func (s *stubMatchmakingCacheStore) deleteStatusSnapshot(_ context.Context, userID matchmakingmodel.UserID) {
	s.statusDeletes = append(s.statusDeletes, userID.Value())
}

func (s *stubMatchmakingCacheStore) deleteWatchSnapshot(_ context.Context, userID matchmakingmodel.UserID) {
	s.watchDeletes = append(s.watchDeletes, userID.Value())
}

func newCacheTestStatusSnapshot(
	status matchmakingmodel.MatchMakingStatus,
	buddyIDValue string,
	buddyUserIDValue string,
) *matchmakingrepository.MyMatchmakingStatusSnapshot {
	var buddyID *buddymodel.BuddyID
	if buddyIDValue != "" {
		id := buddymodel.NewBuddyID(buddyIDValue)
		buddyID = &id
	}
	var buddyUserID *buddymodel.UserID
	if buddyUserIDValue != "" {
		id := buddymodel.NewUserID(buddyUserIDValue)
		buddyUserID = &id
	}
	return &matchmakingrepository.MyMatchmakingStatusSnapshot{
		MatchMakingStatus: status,
		BuddyID:           buddyID,
		BuddyUserID:       buddyUserID,
	}
}

func mustNewCacheTestMatchmakingStatus(t *testing.T, value string) matchmakingmodel.MatchMakingStatus {
	t.Helper()
	status, err := matchmakingmodel.NewMatchMakingStatus(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return status
}

func assertCacheTestUserIDs(t *testing.T, got []string, want []string) {
	t.Helper()
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("expected user ids %v, got %v", want, got)
	}
}
