package repository

import (
	"context"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
)

type MatchedParty struct {
	UserIDs []string
}

type BuddyGroup = matchmakingmodel.BuddyGroup
type WaitingCandidates = matchmakingmodel.WaitingCandidates
type OrganizationWaitingCandidates = matchmakingmodel.OrganizationWaitingCandidates

type MatchWorkerRepository interface {
	TryAdvisoryLock(ctx context.Context, lockKey int64) (bool, error)
	ReleaseAdvisoryLock(ctx context.Context, lockKey int64) error
	FindWaitingUserIDs(ctx context.Context) ([]string, error)
	FindWaitingCandidates(ctx context.Context) ([]OrganizationWaitingCandidates, error)
	ApplyMatchResult(ctx context.Context, parties []MatchedParty, unmatchedUserIDs []string) error
}

type MatchmakingAlgorithmRepository interface {
	CreateMatches(ctx context.Context, userIDs []string) ([]MatchedParty, []string, error)
	CreateMatchesWithBuddyGroups(ctx context.Context, userIDs []string, buddyGroups []BuddyGroup) ([]MatchedParty, []string, []string, error)
}
