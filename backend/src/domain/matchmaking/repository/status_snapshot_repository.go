package repository

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
)

type MyMatchmakingStatusSnapshotRepository interface {
	GetMyMatchmakingStatusSnapshot(ctx context.Context, userID matchmakingmodel.UserID) (*MyMatchmakingStatusSnapshot, error)
}

type MyMatchmakingStatusSnapshot struct {
	MatchMakingStatus matchmakingmodel.MatchMakingStatus
	BuddyFailed       bool
	BuddyID           *buddymodel.BuddyID
	BuddyUserID       *buddymodel.UserID
}
