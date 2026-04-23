package interaction

import (
	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"github.com/google/uuid"
)

type MessageIDGenerator struct{}

func NewMessageIDGenerator() *MessageIDGenerator {
	return &MessageIDGenerator{}
}

func (g *MessageIDGenerator) NewMessageID() (interactionmodel.MessageID, error) {
	return interactionmodel.NewMessageID(uuid.NewString()), nil
}
