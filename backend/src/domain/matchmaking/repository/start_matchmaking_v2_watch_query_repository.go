package repository

import (
	"context"
	"time"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
)

type StartMatchmakingV2WatchQueryRepository interface {
	GetStartMatchmakingV2WatchSnapshot(
		ctx context.Context,
		userID matchmakingmodel.UserID,
		since time.Time,
	) (StartMatchmakingV2WatchSnapshot, error)
}

type StartMatchmakingV2WatchSnapshot struct {
	PartyID           *matchmakingmodel.PartyID
	PartyCreatedAt    *time.Time
	MatchMakingStatus matchmakingmodel.MatchMakingStatus
}
