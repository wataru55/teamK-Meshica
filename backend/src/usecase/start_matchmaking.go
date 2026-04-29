package usecase

import (
	"context"
	"errors"
	"time"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

var ErrMatchmakingAlreadyActive = errors.New("matchmaking already active")

type StartMatchmakingUseCase interface {
	Execute(ctx context.Context, input StartMatchmakingInput) (*matchmakingmodel.PartyID, error)
	Watch(ctx context.Context, input StartMatchmakingInput) (StartMatchmakingWatchResult, error)
}

type StartMatchmakingInput struct {
	UserID      matchmakingmodel.UserID
	RequestedAt time.Time
}

type StartMatchmakingWatchResult struct {
	PartyID  *matchmakingmodel.PartyID
	Canceled bool
}

type startMatchmakingUseCase struct {
	repository matchmakingrepository.MatchmakingRepository
}

func NewStartMatchmakingUseCase(repository matchmakingrepository.MatchmakingRepository) StartMatchmakingUseCase {
	return &startMatchmakingUseCase{repository: repository}
}

func (u *startMatchmakingUseCase) Execute(ctx context.Context, input StartMatchmakingInput) (*matchmakingmodel.PartyID, error) {
	partyID, err := u.repository.FindActivePartyByUserIDSince(ctx, input.UserID, input.RequestedAt)
	if err != nil {
		return nil, err
	}
	if partyID != nil {
		return partyID, nil
	}

	status, err := u.repository.GetMatchMakingStatusByUserID(ctx, input.UserID)
	if err != nil {
		return nil, err
	}

	switch status.Value() {
	case matchmakingmodel.MatchMakingStatusNone:
		waitingStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusWaiting)
		if err != nil {
			return nil, err
		}
		if err := u.repository.UpdateMatchMakingStatusByUserID(ctx, input.UserID, waitingStatus); err != nil {
			return nil, err
		}
	case matchmakingmodel.MatchMakingStatusWaiting, matchmakingmodel.MatchMakingStatusMatched:
		// attach to existing matchmaking flow
	default:
		return nil, ErrMatchmakingAlreadyActive
	}

	return nil, nil
}

func (u *startMatchmakingUseCase) Watch(ctx context.Context, input StartMatchmakingInput) (StartMatchmakingWatchResult, error) {
	partyID, err := u.repository.FindActivePartyByUserIDSince(ctx, input.UserID, input.RequestedAt)
	if err != nil {
		return StartMatchmakingWatchResult{}, err
	}
	if partyID != nil {
		return StartMatchmakingWatchResult{PartyID: partyID}, nil
	}

	status, err := u.repository.GetMatchMakingStatusByUserID(ctx, input.UserID)
	if err != nil {
		return StartMatchmakingWatchResult{}, err
	}
	if status.Value() != matchmakingmodel.MatchMakingStatusWaiting {
		return StartMatchmakingWatchResult{Canceled: true}, nil
	}

	return StartMatchmakingWatchResult{}, nil
}
