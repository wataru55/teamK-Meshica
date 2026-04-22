package repository

import "context"

import interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"

// REVIEW: ListPartiesSummaryとファイル分ける必要あるのか？
type ListPartyParticipantsQueryRepository interface {
	ListPartyParticipants(ctx context.Context, partyID interactionmodel.PartyID) ([]interactionmodel.User, error)
}
