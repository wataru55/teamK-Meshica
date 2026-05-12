package ml

import (
	"context"
	"log/slog"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	destinationrecommenderv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/internal/gen/destination_recommender/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
)

const defaultDestinationRecommendationPriceLevel int32 = 2

type DestinationRecommender struct {
	endpoint string
	conn     *grpc.ClientConn
	client   destinationrecommenderv1.DestinationRecommenderServiceClient
}

func NewGRPCDestinationRecommender(endpoint string) (*DestinationRecommender, error) {
	normalizedEndpoint := normalizeEndpoint(endpoint)
	slog.Info(
		"creating grpc destination recommender",
		"component", "grpc_destination_recommender",
		"endpoint", endpoint,
		"normalized_endpoint", normalizedEndpoint,
	)
	conn, err := grpc.NewClient(normalizedEndpoint, grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		slog.Error(
			"failed to create grpc destination recommender",
			"component", "grpc_destination_recommender",
			"endpoint", endpoint,
			"normalized_endpoint", normalizedEndpoint,
			"err", err,
		)
		return nil, err
	}

	return &DestinationRecommender{
		endpoint: endpoint,
		conn:     conn,
		client:   destinationrecommenderv1.NewDestinationRecommenderServiceClient(conn),
	}, nil
}

func (r *DestinationRecommender) Close() error {
	if err := r.conn.Close(); err != nil {
		slog.Error(
			"failed to close grpc destination recommender",
			"component", "grpc_destination_recommender",
			"endpoint", r.endpoint,
			"err", err,
		)
		return err
	}
	slog.Info(
		"grpc destination recommender closed",
		"component", "grpc_destination_recommender",
		"endpoint", r.endpoint,
	)
	return nil
}

func (r *DestinationRecommender) Recommend(
	ctx context.Context,
	input usecase.DestinationRecommendationInput,
) ([]interactionmodel.Destination, error) {
	logger := slog.With(
		"component", "grpc_destination_recommender",
		"endpoint", r.endpoint,
		"party_id", input.PartyID.Value(),
		"requester_id", input.RequesterID.Value(),
		"max_destination_count", input.MaxDestinationCount,
		"blacklist_destination_ids", destinationIDValues(input.BlacklistDestinationIDs),
	)
	logger.Info("calling destination recommender grpc")

	req := &destinationrecommenderv1.GetDestinationRecommendationRequest{
		PartyId:             input.PartyID.Value(),
		PriceLevel:          defaultDestinationRecommendationPriceLevel,
		MaxDestinationCount: int32(input.MaxDestinationCount),
		Blacklist:           placeIDsFromDestinationIDs(input.BlacklistDestinationIDs),
	}
	resp, err := r.client.GetDestinationRecommendation(ctx, req)
	if err != nil {
		logger.Error("destination recommender grpc failed", "err", err)
		return nil, err
	}
	logger.Info("destination recommender grpc returned", "destination_count", len(resp.GetDestinations()))

	destinations := make([]interactionmodel.Destination, 0, len(resp.GetDestinations()))
	for _, destination := range resp.GetDestinations() {
		if destination.GetId().GetValue() == "" {
			logger.Warn(
				"destination recommender returned destination without id",
				"name", destination.GetName(),
				"url", destination.GetUrl(),
				"latitude", destination.GetLatitude(),
				"longitude", destination.GetLongitude(),
				"image_url", destination.GetImageUrl(),
			)
		}
		logger.Info(
			"destination recommender returned destination",
			"destination_id", destination.GetId().GetValue(),
			"name", destination.GetName(),
			"latitude", destination.GetLatitude(),
			"longitude", destination.GetLongitude(),
			"url", destination.GetUrl(),
			"image_url", destination.GetImageUrl(),
		)
		destinations = append(destinations, interactionmodel.NewDestination(
			interactionmodel.NewDestinationID(destination.GetId().GetValue()),
			destination.GetName(),
			float64(destination.GetLatitude()),
			float64(destination.GetLongitude()),
			destination.GetUrl(),
			nonEmptyStringPtr(destination.GetImageUrl()),
		))
	}
	logger.Info("destination recommender response mapped", "destination_count", len(destinations))
	return destinations, nil
}

func destinationIDValues(destinationIDs []interactionmodel.DestinationID) []string {
	values := make([]string, 0, len(destinationIDs))
	for _, destinationID := range destinationIDs {
		values = append(values, destinationID.Value())
	}
	return values
}

func placeIDsFromDestinationIDs(destinationIDs []interactionmodel.DestinationID) []*destinationrecommenderv1.PlaceID {
	placeIDs := make([]*destinationrecommenderv1.PlaceID, 0, len(destinationIDs))
	for _, destinationID := range destinationIDs {
		placeIDs = append(placeIDs, &destinationrecommenderv1.PlaceID{
			Value: destinationID.Value(),
		})
	}
	return placeIDs
}

func nonEmptyStringPtr(value string) *string {
	if value == "" {
		return nil
	}
	return &value
}
