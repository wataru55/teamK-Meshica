package matchmaking

import (
	"context"
	"encoding/json"
	"errors"
	"log/slog"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	"github.com/redis/go-redis/v9"
)

type MatchmakingCache struct {
	client *redis.Client
	config MatchmakingCacheConfig
	logger *slog.Logger
}

func NewMatchmakingCache(client *redis.Client, config MatchmakingCacheConfig) *MatchmakingCache {
	return &MatchmakingCache{
		client: client,
		config: config,
		logger: slog.Default(),
	}
}

func (c *MatchmakingCache) Close() error {
	return c.client.Close()
}

type CachedMatchmakingRepository struct {
	origin cachedMatchmakingOrigin
	cache  matchmakingCacheStore
	logger *slog.Logger
}

type cachedMatchmakingOrigin interface {
	GetMatchMakingStatusByUserID(
		ctx context.Context,
		userID matchmakingmodel.UserID,
	) (matchmakingmodel.MatchMakingStatus, error)
	GetMyMatchmakingStatusSnapshot(
		ctx context.Context,
		userID matchmakingmodel.UserID,
	) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error)
	GetStartMatchmakingV2WatchSnapshot(
		ctx context.Context,
		userID matchmakingmodel.UserID,
		since time.Time,
	) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error)
	UpdateMatchMakingStatusByUserID(
		ctx context.Context,
		userID matchmakingmodel.UserID,
		status matchmakingmodel.MatchMakingStatus,
	) error
	StartWaitingWithBuddyByUserID(ctx context.Context, userID matchmakingmodel.UserID) error
	FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	FindActivePartyByUserIDSince(
		ctx context.Context,
		userID matchmakingmodel.UserID,
		since time.Time,
	) (*matchmakingmodel.PartyID, error)
	CountWaitingUsers(ctx context.Context) (uint32, error)
}

type matchmakingCacheStore interface {
	getStatusSnapshot(
		ctx context.Context,
		userID matchmakingmodel.UserID,
	) (*matchmakingrepository.MyMatchmakingStatusSnapshot, bool)
	setStatusSnapshot(
		ctx context.Context,
		userID matchmakingmodel.UserID,
		snapshot *matchmakingrepository.MyMatchmakingStatusSnapshot,
	)
	getWatchSnapshot(
		ctx context.Context,
		userID matchmakingmodel.UserID,
		since time.Time,
	) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, bool)
	setWatchSnapshot(
		ctx context.Context,
		userID matchmakingmodel.UserID,
		snapshot matchmakingrepository.StartMatchmakingV2WatchSnapshot,
	)
	deleteUserCaches(ctx context.Context, userID matchmakingmodel.UserID)
	deleteStatusSnapshot(ctx context.Context, userID matchmakingmodel.UserID)
	deleteWatchSnapshot(ctx context.Context, userID matchmakingmodel.UserID)
}

func NewCachedMatchmakingRepository(
	origin *PostgresMatchmakingRepository,
	cache *MatchmakingCache,
) *CachedMatchmakingRepository {
	return &CachedMatchmakingRepository{
		origin: origin,
		cache:  cache,
		logger: slog.Default(),
	}
}

func (r *CachedMatchmakingRepository) GetMatchMakingStatusByUserID(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (matchmakingmodel.MatchMakingStatus, error) {
	snapshot, err := r.GetMyMatchmakingStatusSnapshot(ctx, userID)
	if err == nil {
		return snapshot.MatchMakingStatus, nil
	}
	return r.origin.GetMatchMakingStatusByUserID(ctx, userID)
}

func (r *CachedMatchmakingRepository) GetMyMatchmakingStatusSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error) {
	if snapshot, ok := r.cache.getStatusSnapshot(ctx, userID); ok {
		return snapshot, nil
	}

	snapshot, err := r.origin.GetMyMatchmakingStatusSnapshot(ctx, userID)
	if err != nil {
		return nil, err
	}
	r.cache.setStatusSnapshot(ctx, userID, snapshot)
	return snapshot, nil
}

func (r *CachedMatchmakingRepository) GetStartMatchmakingV2WatchSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error) {
	if snapshot, ok := r.cache.getWatchSnapshot(ctx, userID, since); ok {
		return snapshot, nil
	}

	snapshot, err := r.origin.GetStartMatchmakingV2WatchSnapshot(ctx, userID, since)
	if err != nil {
		return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, err
	}
	r.cache.setWatchSnapshot(ctx, userID, snapshot)
	return snapshot, nil
}

func (r *CachedMatchmakingRepository) UpdateMatchMakingStatusByUserID(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	status matchmakingmodel.MatchMakingStatus,
) error {
	if err := r.origin.UpdateMatchMakingStatusByUserID(ctx, userID, status); err != nil {
		return err
	}
	r.refreshUserCaches(ctx, userID)
	return nil
}

func (r *CachedMatchmakingRepository) StartWaitingWithBuddyByUserID(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) error {
	if err := r.origin.StartWaitingWithBuddyByUserID(ctx, userID); err != nil {
		return err
	}
	snapshot, ok := r.refreshUserCaches(ctx, userID)
	if ok && snapshot.BuddyUserID != nil {
		r.refreshUserCaches(ctx, matchmakingmodel.NewUserID(snapshot.BuddyUserID.Value()))
	}
	return nil
}

func (r *CachedMatchmakingRepository) FindActivePartyByUserID(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingmodel.PartyID, error) {
	return r.origin.FindActivePartyByUserID(ctx, userID)
}

func (r *CachedMatchmakingRepository) FindActivePartyByUserIDSince(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (*matchmakingmodel.PartyID, error) {
	return r.origin.FindActivePartyByUserIDSince(ctx, userID, since)
}

func (r *CachedMatchmakingRepository) CountWaitingUsers(ctx context.Context) (uint32, error) {
	return r.origin.CountWaitingUsers(ctx)
}

func (r *CachedMatchmakingRepository) RefreshUserStatusSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) {
	r.refreshUserStatusSnapshot(ctx, userID)
}

func (r *CachedMatchmakingRepository) refreshUserCaches(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingrepository.MyMatchmakingStatusSnapshot, bool) {
	snapshot, ok := r.refreshUserStatusSnapshot(ctx, userID)
	if !ok {
		r.cache.deleteWatchSnapshot(ctx, userID)
		return nil, false
	}
	r.refreshUserWatchSnapshot(ctx, userID)
	return snapshot, true
}

func (r *CachedMatchmakingRepository) refreshUserStatusSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingrepository.MyMatchmakingStatusSnapshot, bool) {
	snapshot, err := r.origin.GetMyMatchmakingStatusSnapshot(ctx, userID)
	if err != nil {
		r.cache.deleteStatusSnapshot(ctx, userID)
		r.logger.Warn("failed to refresh matchmaking status cache", "user_id", userID.Value(), "err", err)
		return nil, false
	}
	r.cache.deleteStatusSnapshot(ctx, userID)
	r.cache.setStatusSnapshot(ctx, userID, snapshot)
	return snapshot, true
}

func (r *CachedMatchmakingRepository) refreshUserWatchSnapshot(ctx context.Context, userID matchmakingmodel.UserID) {
	watchSnapshot, err := r.origin.GetStartMatchmakingV2WatchSnapshot(ctx, userID, time.Now().Add(-24*time.Hour))
	if err != nil {
		r.cache.deleteWatchSnapshot(ctx, userID)
		r.logger.Warn("failed to refresh matchmaking watch cache", "user_id", userID.Value(), "err", err)
		return
	}
	r.cache.deleteWatchSnapshot(ctx, userID)
	r.cache.setWatchSnapshot(ctx, userID, watchSnapshot)
}

type CachedMatchWorkerRepository struct {
	origin            matchmakingrepository.MatchWorkerRepository
	matchmakingLookup matchWorkerMatchmakingLookup
	cache             matchmakingCacheStore
	logger            *slog.Logger
}

type matchWorkerMatchmakingLookup interface {
	GetMyMatchmakingStatusSnapshot(
		ctx context.Context,
		userID matchmakingmodel.UserID,
	) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error)
	FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	FindBuddyPeerUserIDsByUserIDs(ctx context.Context, userIDs []string) ([]string, error)
}

func NewCachedMatchWorkerRepository(
	origin matchmakingrepository.MatchWorkerRepository,
	matchmakingLookup *PostgresMatchmakingRepository,
	cache *MatchmakingCache,
) *CachedMatchWorkerRepository {
	return &CachedMatchWorkerRepository{
		origin:            origin,
		matchmakingLookup: matchmakingLookup,
		cache:             cache,
		logger:            slog.Default(),
	}
}

func (r *CachedMatchWorkerRepository) TryAdvisoryLock(ctx context.Context, lockKey int64) (bool, error) {
	return r.origin.TryAdvisoryLock(ctx, lockKey)
}

func (r *CachedMatchWorkerRepository) ReleaseAdvisoryLock(ctx context.Context, lockKey int64) error {
	return r.origin.ReleaseAdvisoryLock(ctx, lockKey)
}

func (r *CachedMatchWorkerRepository) FindWaitingUserIDs(ctx context.Context) ([]string, error) {
	return r.origin.FindWaitingUserIDs(ctx)
}

func (r *CachedMatchWorkerRepository) FindWaitingCandidates(
	ctx context.Context,
) ([]matchmakingrepository.OrganizationWaitingCandidates, error) {
	return r.origin.FindWaitingCandidates(ctx)
}

func (r *CachedMatchWorkerRepository) ApplyMatchResult(
	ctx context.Context,
	parties []matchmakingrepository.MatchedParty,
	unmatchedUserIDs []string,
) error {
	matchedUserIDs := matchedUserIDsFromParties(parties)
	buddyPeerUserIDs := r.findMatchedBuddyPeerUserIDs(ctx, matchedUserIDs)
	if err := r.origin.ApplyMatchResult(ctx, parties, unmatchedUserIDs); err != nil {
		return err
	}

	now := time.Now()
	refreshedUserIDs := make(map[string]struct{}, len(matchedUserIDs)+len(unmatchedUserIDs)+len(buddyPeerUserIDs))
	for _, party := range parties {
		for _, rawUserID := range party.UserIDs {
			userID := matchmakingmodel.NewUserID(rawUserID)
			r.refreshMatchedUser(ctx, userID, now)
			refreshedUserIDs[rawUserID] = struct{}{}
		}
	}
	for _, rawUserID := range unmatchedUserIDs {
		if _, ok := refreshedUserIDs[rawUserID]; ok {
			continue
		}
		userID := matchmakingmodel.NewUserID(rawUserID)
		r.refreshWaitingUser(ctx, userID)
		refreshedUserIDs[rawUserID] = struct{}{}
	}
	for _, rawUserID := range buddyPeerUserIDs {
		if _, ok := refreshedUserIDs[rawUserID]; ok {
			continue
		}
		userID := matchmakingmodel.NewUserID(rawUserID)
		r.refreshWaitingUser(ctx, userID)
		refreshedUserIDs[rawUserID] = struct{}{}
	}
	return nil
}

func matchedUserIDsFromParties(parties []matchmakingrepository.MatchedParty) []string {
	userIDs := make([]string, 0)
	for _, party := range parties {
		userIDs = append(userIDs, party.UserIDs...)
	}
	return userIDs
}

func (r *CachedMatchWorkerRepository) findMatchedBuddyPeerUserIDs(
	ctx context.Context,
	matchedUserIDs []string,
) []string {
	peerUserIDs, err := r.matchmakingLookup.FindBuddyPeerUserIDsByUserIDs(ctx, matchedUserIDs)
	if err != nil {
		r.logger.Warn("failed to find matched buddy peer user ids", "err", err)
		return nil
	}
	return peerUserIDs
}

func (r *CachedMatchWorkerRepository) refreshMatchedUser(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	matchedAt time.Time,
) {
	statusSnapshot, err := r.matchmakingLookup.GetMyMatchmakingStatusSnapshot(ctx, userID)
	if err != nil {
		r.cache.deleteUserCaches(ctx, userID)
		r.logger.Warn("failed to refresh matched status cache", "user_id", userID.Value(), "err", err)
		return
	}
	r.cache.deleteStatusSnapshot(ctx, userID)
	r.cache.setStatusSnapshot(ctx, userID, statusSnapshot)

	partyID, err := r.matchmakingLookup.FindActivePartyByUserID(ctx, userID)
	if err != nil {
		r.cache.deleteWatchSnapshot(ctx, userID)
		r.logger.Warn("failed to refresh matched watch cache", "user_id", userID.Value(), "err", err)
		return
	}
	if partyID == nil {
		r.cache.deleteWatchSnapshot(ctx, userID)
		return
	}

	noneStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusNone)
	if err != nil {
		r.logger.Warn("failed to build matched watch status", "user_id", userID.Value(), "err", err)
		return
	}
	r.cache.deleteWatchSnapshot(ctx, userID)
	r.cache.setWatchSnapshot(ctx, userID, matchmakingrepository.StartMatchmakingV2WatchSnapshot{
		PartyID:           partyID,
		PartyCreatedAt:    &matchedAt,
		MatchMakingStatus: noneStatus,
	})
}

func (r *CachedMatchWorkerRepository) refreshWaitingUser(ctx context.Context, userID matchmakingmodel.UserID) {
	statusSnapshot, err := r.matchmakingLookup.GetMyMatchmakingStatusSnapshot(ctx, userID)
	if err != nil {
		r.cache.deleteUserCaches(ctx, userID)
		r.logger.Warn("failed to refresh unmatched status cache", "user_id", userID.Value(), "err", err)
		return
	}
	r.cache.deleteStatusSnapshot(ctx, userID)
	r.cache.setStatusSnapshot(ctx, userID, statusSnapshot)
	r.cache.deleteWatchSnapshot(ctx, userID)
	r.cache.setWatchSnapshot(ctx, userID, matchmakingrepository.StartMatchmakingV2WatchSnapshot{
		MatchMakingStatus: statusSnapshot.MatchMakingStatus,
	})
}

type statusCacheValue struct {
	MatchMakingStatus string `json:"match_making_status"`
	BuddyFailed       bool   `json:"buddy_failed"`
	BuddyID           string `json:"buddy_id,omitempty"`
	BuddyUserID       string `json:"buddy_user_id,omitempty"`
}

type watchCacheValue struct {
	MatchMakingStatus string    `json:"match_making_status"`
	PartyID           string    `json:"party_id,omitempty"`
	PartyCreatedAt    time.Time `json:"party_created_at,omitempty"`
}

func (c *MatchmakingCache) getStatusSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingrepository.MyMatchmakingStatusSnapshot, bool) {
	payload, err := c.client.Get(ctx, c.statusKey(userID)).Bytes()
	if errors.Is(err, redis.Nil) {
		return nil, false
	}
	if err != nil {
		c.logger.Warn("failed to get matchmaking status cache", "user_id", userID.Value(), "err", err)
		return nil, false
	}

	var value statusCacheValue
	if err := json.Unmarshal(payload, &value); err != nil {
		c.logger.Warn("failed to decode matchmaking status cache", "user_id", userID.Value(), "err", err)
		c.deleteStatusSnapshot(ctx, userID)
		return nil, false
	}

	status, err := matchmakingmodel.NewMatchMakingStatus(value.MatchMakingStatus)
	if err != nil {
		c.deleteStatusSnapshot(ctx, userID)
		return nil, false
	}

	var buddyID *buddymodel.BuddyID
	if value.BuddyID != "" {
		id := buddymodel.NewBuddyID(value.BuddyID)
		buddyID = &id
	}
	var buddyUserID *buddymodel.UserID
	if value.BuddyUserID != "" {
		id := buddymodel.NewUserID(value.BuddyUserID)
		buddyUserID = &id
	}

	return &matchmakingrepository.MyMatchmakingStatusSnapshot{
		MatchMakingStatus: status,
		BuddyFailed:       value.BuddyFailed,
		BuddyID:           buddyID,
		BuddyUserID:       buddyUserID,
	}, true
}

func (c *MatchmakingCache) setStatusSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	snapshot *matchmakingrepository.MyMatchmakingStatusSnapshot,
) {
	if snapshot == nil {
		c.deleteStatusSnapshot(ctx, userID)
		return
	}

	value := statusCacheValue{
		MatchMakingStatus: snapshot.MatchMakingStatus.Value(),
		BuddyFailed:       snapshot.BuddyFailed,
	}
	if snapshot.BuddyID != nil {
		value.BuddyID = snapshot.BuddyID.Value()
	}
	if snapshot.BuddyUserID != nil {
		value.BuddyUserID = snapshot.BuddyUserID.Value()
	}
	c.setJSON(ctx, c.statusKey(userID), value, c.config.StatusTTL)
}

func (c *MatchmakingCache) getWatchSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, bool) {
	payload, err := c.client.Get(ctx, c.watchKey(userID)).Bytes()
	if errors.Is(err, redis.Nil) {
		return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, false
	}
	if err != nil {
		c.logger.Warn("failed to get matchmaking watch cache", "user_id", userID.Value(), "err", err)
		return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, false
	}

	var value watchCacheValue
	if err := json.Unmarshal(payload, &value); err != nil {
		c.logger.Warn("failed to decode matchmaking watch cache", "user_id", userID.Value(), "err", err)
		c.deleteWatchSnapshot(ctx, userID)
		return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, false
	}

	status, err := matchmakingmodel.NewMatchMakingStatus(value.MatchMakingStatus)
	if err != nil {
		c.deleteWatchSnapshot(ctx, userID)
		return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, false
	}

	var partyID *matchmakingmodel.PartyID
	var partyCreatedAt *time.Time
	if value.PartyID != "" {
		if value.PartyCreatedAt.IsZero() || value.PartyCreatedAt.Before(since) {
			return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, false
		}
		id := matchmakingmodel.NewPartyID(value.PartyID)
		partyID = &id
		createdAt := value.PartyCreatedAt
		partyCreatedAt = &createdAt
	}

	return matchmakingrepository.StartMatchmakingV2WatchSnapshot{
		PartyID:           partyID,
		PartyCreatedAt:    partyCreatedAt,
		MatchMakingStatus: status,
	}, true
}

func (c *MatchmakingCache) setWatchSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	snapshot matchmakingrepository.StartMatchmakingV2WatchSnapshot,
) {
	value := watchCacheValue{MatchMakingStatus: snapshot.MatchMakingStatus.Value()}
	ttl := c.config.StatusTTL
	if snapshot.PartyID != nil {
		value.PartyID = snapshot.PartyID.Value()
		if snapshot.PartyCreatedAt != nil {
			value.PartyCreatedAt = *snapshot.PartyCreatedAt
		} else {
			value.PartyCreatedAt = time.Now()
		}
		ttl = c.config.PartyTTL
	} else if snapshot.MatchMakingStatus.Value() == matchmakingmodel.MatchMakingStatusWaiting {
		ttl = c.config.WaitingWatchTTL
	}
	c.setJSON(ctx, c.watchKey(userID), value, ttl)
}

func (c *MatchmakingCache) setJSON(ctx context.Context, key string, value any, ttl time.Duration) {
	payload, err := json.Marshal(value)
	if err != nil {
		c.logger.Warn("failed to encode matchmaking cache", "key", key, "err", err)
		return
	}
	if err := c.client.Set(ctx, key, payload, ttl).Err(); err != nil {
		c.logger.Warn("failed to set matchmaking cache", "key", key, "err", err)
	}
}

func (c *MatchmakingCache) deleteUserCaches(ctx context.Context, userID matchmakingmodel.UserID) {
	if err := c.client.Del(ctx, c.statusKey(userID), c.watchKey(userID)).Err(); err != nil {
		c.logger.Warn("failed to delete matchmaking user cache", "user_id", userID.Value(), "err", err)
	}
}

func (c *MatchmakingCache) deleteStatusSnapshot(ctx context.Context, userID matchmakingmodel.UserID) {
	if err := c.client.Del(ctx, c.statusKey(userID)).Err(); err != nil {
		c.logger.Warn("failed to delete matchmaking status cache", "user_id", userID.Value(), "err", err)
	}
}

func (c *MatchmakingCache) deleteWatchSnapshot(ctx context.Context, userID matchmakingmodel.UserID) {
	if err := c.client.Del(ctx, c.watchKey(userID)).Err(); err != nil {
		c.logger.Warn("failed to delete matchmaking watch cache", "user_id", userID.Value(), "err", err)
	}
}

func (c *MatchmakingCache) statusKey(userID matchmakingmodel.UserID) string {
	return c.config.KeyPrefix + ":matchmaking:user:" + userID.Value() + ":status"
}

func (c *MatchmakingCache) watchKey(userID matchmakingmodel.UserID) string {
	return c.config.KeyPrefix + ":matchmaking:user:" + userID.Value() + ":watch"
}
