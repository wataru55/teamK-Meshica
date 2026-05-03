package interaction

import (
	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"github.com/google/uuid"
)

type TopicRecommendationRequestIDGenerator struct{}

func NewTopicRecommendationRequestIDGenerator() *TopicRecommendationRequestIDGenerator {
	return &TopicRecommendationRequestIDGenerator{}
}

func (g *TopicRecommendationRequestIDGenerator) NewTopicRecommendationRequestID() (interactionmodel.TopicRecommendationRequestID, error) {
	return interactionmodel.NewTopicRecommendationRequestID(uuid.NewString()), nil
}
