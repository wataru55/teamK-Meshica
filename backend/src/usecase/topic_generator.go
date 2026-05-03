package usecase

import (
	"context"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type TopicGenerationInput struct {
	PartyID    interactionmodel.PartyID
	TopicCount int
}

type TopicGenerator interface {
	Generate(
		ctx context.Context,
		input TopicGenerationInput,
	) ([]interactionmodel.GeneratedTopic, error)
}
