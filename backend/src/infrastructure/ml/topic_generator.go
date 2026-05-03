package ml

import (
	"context"
	"log/slog"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	topicgeneratorv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/internal/gen/topic_generator/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
)

type TopicGenerator struct {
	endpoint string
	conn     *grpc.ClientConn
	client   topicgeneratorv1.TopicGeneratorServiceClient
}

var _ usecase.TopicGenerator = (*TopicGenerator)(nil)

func NewGRPCTopicGenerator(endpoint string) (*TopicGenerator, error) {
	normalizedEndpoint := normalizeEndpoint(endpoint)
	slog.Info(
		"creating grpc topic generator",
		"component", "grpc_topic_generator",
		"endpoint", endpoint,
		"normalized_endpoint", normalizedEndpoint,
	)
	conn, err := grpc.NewClient(normalizedEndpoint, grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		return nil, err
	}

	return &TopicGenerator{
		endpoint: endpoint,
		conn:     conn,
		client:   topicgeneratorv1.NewTopicGeneratorServiceClient(conn),
	}, nil
}

func (g *TopicGenerator) Close() error {
	return g.conn.Close()
}

func (g *TopicGenerator) Generate(
	ctx context.Context,
	input usecase.TopicGenerationInput,
) ([]interactionmodel.GeneratedTopic, error) {
	resp, err := g.client.GenerateTopic(ctx, &topicgeneratorv1.GenerateTopicRequest{
		PartyId:    input.PartyID.Value(),
		TopicCount: int32(input.TopicCount),
	})
	if err != nil {
		return nil, err
	}

	topics := make([]interactionmodel.GeneratedTopic, 0, len(resp.GetTopics()))
	for _, topic := range resp.GetTopics() {
		generatedTopic, err := interactionmodel.NewGeneratedTopic(topic.GetRank(), topic.GetName())
		if err != nil {
			return nil, err
		}
		topics = append(topics, generatedTopic)
	}
	return topics, nil
}
