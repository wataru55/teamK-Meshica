package usecase

import (
	"context"
	"time"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
)

type StartMatchmakingV2Repository interface {
	FindActivePartyByUserIDSince(ctx context.Context, userID matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error)
	StartWaitingWithBuddyByUserID(ctx context.Context, userID matchmakingmodel.UserID) error
}

type StartMatchmakingV2UseCase interface {
	Execute(ctx context.Context, input StartMatchmakingV2Input) (*matchmakingmodel.PartyID, error)
}

type StartMatchmakingV2Input struct {
	UserID      matchmakingmodel.UserID
	RequestedAt time.Time
}

type startMatchmakingV2UseCase struct {
	repository StartMatchmakingV2Repository
}

func NewStartMatchmakingV2UseCase(repository StartMatchmakingV2Repository) StartMatchmakingV2UseCase {
	return &startMatchmakingV2UseCase{repository: repository}
}

func (u *startMatchmakingV2UseCase) Execute(ctx context.Context, input StartMatchmakingV2Input) (*matchmakingmodel.PartyID, error) {
	partyID, err := u.repository.FindActivePartyByUserIDSince(ctx, input.UserID, input.RequestedAt)
	if err != nil {
		return nil, err
	}
	if partyID != nil {
		return partyID, nil
	}

	if err := u.repository.StartWaitingWithBuddyByUserID(ctx, input.UserID); err != nil {
		return nil, err
	}

	return nil, nil
}
