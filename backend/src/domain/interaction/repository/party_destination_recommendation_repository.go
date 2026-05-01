package repository

import "context"

import interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"

type PartyDestinationRecommendationRepository interface {
	FindByPartyID(
		ctx context.Context,
		partyID interactionmodel.PartyID,
	) (*interactionmodel.PartyDestinationRecommendation, error)
	Save(
		ctx context.Context,
		recommendation *interactionmodel.PartyDestinationRecommendation,
		recommendedDestinations []interactionmodel.Destination,
	) error
}
