package repository

import "context"

import interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"

type ListPartyMessagesQueryRepository interface {
	ListLatestPartyMessages(
		ctx context.Context,
		partyID interactionmodel.PartyID,
		limit int32,
	) ([]*interactionmodel.Message, error)
	ListPartyMessagesBefore(
		ctx context.Context,
		partyID interactionmodel.PartyID,
		beforeMessageID interactionmodel.MessageID,
		limit int32,
	) ([]*interactionmodel.Message, error)
}
