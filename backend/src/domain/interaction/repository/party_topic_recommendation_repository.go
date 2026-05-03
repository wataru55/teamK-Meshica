package repository

import "context"

import interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"

type PartyTopicRecommendationRepository interface {
	FindByPartyID(
		ctx context.Context,
		partyID interactionmodel.PartyID,
	) (*interactionmodel.PartyTopicRecommendation, error)
	Save(
		ctx context.Context,
		recommendation *interactionmodel.PartyTopicRecommendation,
	) error
}
