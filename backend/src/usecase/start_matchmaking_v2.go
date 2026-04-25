package usecase

import (
	"context"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
)

type StartMatchmakingV2Repository interface {
	FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	StartWaitingWithBuddyByUserID(ctx context.Context, userID matchmakingmodel.UserID) error
}

type StartMatchmakingV2UseCase interface {
	Execute(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
}

type startMatchmakingV2UseCase struct {
	repository StartMatchmakingV2Repository
}

func NewStartMatchmakingV2UseCase(repository StartMatchmakingV2Repository) StartMatchmakingV2UseCase {
	return &startMatchmakingV2UseCase{repository: repository}
}

func (u *startMatchmakingV2UseCase) Execute(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error) {
	partyID, err := u.repository.FindActivePartyByUserID(ctx, userID)
	if err != nil {
		return nil, err
	}
	if partyID != nil {
		return partyID, nil
	}

	if err := u.repository.StartWaitingWithBuddyByUserID(ctx, userID); err != nil {
		return nil, err
	}

	return nil, nil
}
