package ml

import (
	"context"
	"log/slog"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

type MockTopicGenerator struct {
	topics []interactionmodel.GeneratedTopic
}

var _ usecase.TopicGenerator = (*MockTopicGenerator)(nil)

func NewMockTopicGenerator() *MockTopicGenerator {
	slog.Info("creating mock topic generator", "component", "mock_topic_generator")
	return &MockTopicGenerator{
		topics: []interactionmodel.GeneratedTopic{
			mustMockGeneratedTopic(1, "最近ハマっているランチのお店"),
			mustMockGeneratedTopic(2, "週末に行ってみたい場所"),
			mustMockGeneratedTopic(3, "最近知って便利だったツール"),
		},
	}
}

func (g *MockTopicGenerator) Generate(
	ctx context.Context,
	input usecase.TopicGenerationInput,
) ([]interactionmodel.GeneratedTopic, error) {
	return append([]interactionmodel.GeneratedTopic(nil), g.topics...), nil
}

func mustMockGeneratedTopic(rank int32, name string) interactionmodel.GeneratedTopic {
	topic, err := interactionmodel.NewGeneratedTopic(rank, name)
	if err != nil {
		panic(err)
	}
	return topic
}
