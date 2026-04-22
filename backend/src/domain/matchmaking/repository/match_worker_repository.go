package repository

import "context"

type MatchedParty struct {
	UserIDs []string
}

type MatchWorkerRepository interface {
	TryAdvisoryLock(ctx context.Context, lockKey int64) (bool, error)
	ReleaseAdvisoryLock(ctx context.Context, lockKey int64) error
	FindWaitingUserIDs(ctx context.Context) ([]string, error)
	ApplyMatchResult(ctx context.Context, parties []MatchedParty, unmatchedUserIDs []string) error
}

type MatchmakingAlgorithmRepository interface {
	CreateMatches(ctx context.Context, userIDs []string) ([]MatchedParty, []string, error)
}
