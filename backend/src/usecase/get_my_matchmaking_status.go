package usecase

import (
	"context"

	publicmatchmakingv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

type GetMyMatchmakingStatusUseCase interface {
	Execute(ctx context.Context, userID matchmakingmodel.UserID) (publicmatchmakingv1.MatchmakingStatus, error)
}

type getMyMatchmakingStatusUseCase struct {
	repository matchmakingrepository.MatchmakingRepository
}

func NewGetMyMatchmakingStatusUseCase(repository matchmakingrepository.MatchmakingRepository) GetMyMatchmakingStatusUseCase {
	return &getMyMatchmakingStatusUseCase{repository: repository}
}

func (u *getMyMatchmakingStatusUseCase) Execute(ctx context.Context, userID matchmakingmodel.UserID) (publicmatchmakingv1.MatchmakingStatus, error) {
	partyID, err := u.repository.FindActivePartyByUserID(ctx, userID)
	if err != nil {
		return publicmatchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_UNSPECIFIED, err
	}
	if partyID != nil {
		return publicmatchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_NONE, nil
	}

	status, err := u.repository.GetMatchMakingStatusByUserID(ctx, userID)
	if err != nil {
		return publicmatchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_UNSPECIFIED, err
	}

	switch status.Value() {
	case matchmakingmodel.MatchMakingStatusNone:
		return publicmatchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_NONE, nil
	case matchmakingmodel.MatchMakingStatusWaiting, matchmakingmodel.MatchMakingStatusMatched:
		return publicmatchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_WAITING, nil
	default:
		return publicmatchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_UNSPECIFIED, nil
	}
}
