package repository

import "context"

import matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"

type PartyRepository interface {
	FindByID(ctx context.Context, id matchmakingmodel.PartyID) (*matchmakingmodel.Party, error)
	FindActiveByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.Party, error)
	Create(ctx context.Context, party *matchmakingmodel.Party) error
	Update(ctx context.Context, party *matchmakingmodel.Party) error
}
