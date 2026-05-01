package usecase

import (
	"context"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type DestinationRecommendationInput struct {
	PartyID                 interactionmodel.PartyID
	RequesterID             interactionmodel.UserID
	MaxDestinationCount     int
	BlacklistDestinationIDs []interactionmodel.DestinationID
}

type DestinationRecommender interface {
	Recommend(
		ctx context.Context,
		input DestinationRecommendationInput,
	) ([]interactionmodel.Destination, error)
}
