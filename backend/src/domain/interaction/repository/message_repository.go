package repository

import "context"

import interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"

type MessageRepository interface {
	FindByID(ctx context.Context, id interactionmodel.MessageID) (*interactionmodel.Message, error)
	ListByPartyID(ctx context.Context, partyID interactionmodel.PartyID) ([]*interactionmodel.Message, error)
	Create(ctx context.Context, message *interactionmodel.Message) error
}
