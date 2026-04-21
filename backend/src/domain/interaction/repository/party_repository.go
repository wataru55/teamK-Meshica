package repository

import "context"

import interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"

type PartyRepository interface {
	FindByID(ctx context.Context, id interactionmodel.PartyID) (*interactionmodel.Party, error)
	FindActiveByUserID(ctx context.Context, userID interactionmodel.UserID) (*interactionmodel.Party, error)
	HasUser(ctx context.Context, partyID interactionmodel.PartyID, userID interactionmodel.UserID) (bool, error)
	Create(ctx context.Context, party *interactionmodel.Party) error
	Update(ctx context.Context, party *interactionmodel.Party) error
}
