package interaction

import (
	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"github.com/google/uuid"
)

type DestinationRecommendationRequestIDGenerator struct{}

func NewDestinationRecommendationRequestIDGenerator() *DestinationRecommendationRequestIDGenerator {
	return &DestinationRecommendationRequestIDGenerator{}
}

func (g *DestinationRecommendationRequestIDGenerator) NewDestinationRecommendationRequestID() (interactionmodel.DestinationRecommendationRequestID, error) {
	return interactionmodel.NewDestinationRecommendationRequestID(uuid.NewString()), nil
}
