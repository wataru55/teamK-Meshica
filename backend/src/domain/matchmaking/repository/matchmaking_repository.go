package repository

import (
	"context"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
)

type MatchmakingRepository interface {
	GetMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error)
	UpdateMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error
	FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	CountWaitingUsers(ctx context.Context) (uint32, error)
}
