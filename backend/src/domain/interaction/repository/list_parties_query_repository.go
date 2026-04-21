package repository

import "context"

import interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"

// REVIEW: これ、どこで定義するのが正解なんや、、、？？
type ListPartiesSummary struct {
	Party       *interactionmodel.Party
	LastMessage *interactionmodel.Message
}

type ListPartiesQueryRepository interface {
	ListPartiesByUserID(ctx context.Context, userID interactionmodel.UserID) ([]ListPartiesSummary, error)
}
