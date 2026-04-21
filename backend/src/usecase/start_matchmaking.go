package usecase

import (
	"context"
	"errors"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

var ErrMatchmakingAlreadyActive = errors.New("matchmaking already active")

type StartMatchmakingUseCase interface {
	Execute(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
}

type startMatchmakingUseCase struct {
	repository matchmakingrepository.MatchmakingRepository
}

func NewStartMatchmakingUseCase(repository matchmakingrepository.MatchmakingRepository) StartMatchmakingUseCase {
	return &startMatchmakingUseCase{repository: repository}
}

func (u *startMatchmakingUseCase) Execute(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error) {
	partyID, err := u.repository.FindActivePartyByUserID(ctx, userID)
	if err != nil {
		return nil, err
	}
	if partyID != nil {
		return partyID, nil
	}

	status, err := u.repository.GetMatchMakingStatusByUserID(ctx, userID)
	if err != nil {
		return nil, err
	}

	switch status.Value() {
	case matchmakingmodel.MatchMakingStatusNone:
		waitingStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusWaiting)
		if err != nil {
			return nil, err
		}
		if err := u.repository.UpdateMatchMakingStatusByUserID(ctx, userID, waitingStatus); err != nil {
			return nil, err
		}
	case matchmakingmodel.MatchMakingStatusWaiting, matchmakingmodel.MatchMakingStatusMatched:
		// attach to existing matchmaking flow
	default:
		return nil, ErrMatchmakingAlreadyActive
	}

	return nil, nil
}
