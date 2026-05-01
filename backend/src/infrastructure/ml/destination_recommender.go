package ml

import (
	"context"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	destinationrecommenderv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/internal/gen/destination_recommender/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
)

type DestinationRecommender struct {
	conn   *grpc.ClientConn
	client destinationrecommenderv1.DestinationRecommenderServiceClient
}

func NewGRPCDestinationRecommender(endpoint string) (*DestinationRecommender, error) {
	conn, err := grpc.NewClient(normalizeEndpoint(endpoint), grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		return nil, err
	}

	return &DestinationRecommender{
		conn:   conn,
		client: destinationrecommenderv1.NewDestinationRecommenderServiceClient(conn),
	}, nil
}

func (r *DestinationRecommender) Close() error {
	return r.conn.Close()
}

func (r *DestinationRecommender) Recommend(
	ctx context.Context,
	input usecase.DestinationRecommendationInput,
) ([]interactionmodel.Destination, error) {
	resp, err := r.client.GetDestinationRecommendation(ctx, &destinationrecommenderv1.GetDestinationRecommendationRequest{
		PartyId:             input.PartyID.Value(),
		MaxDestinationCount: int32(input.MaxDestinationCount),
		Blacklist:           placeIDsFromDestinationIDs(input.BlacklistDestinationIDs),
	})
	if err != nil {
		return nil, err
	}

	destinations := make([]interactionmodel.Destination, 0, len(resp.GetDestinations()))
	for _, destination := range resp.GetDestinations() {
		destinations = append(destinations, interactionmodel.NewDestination(
			interactionmodel.NewDestinationID(destination.GetId().GetValue()),
			destination.GetName(),
			float64(destination.GetLatitude()),
			float64(destination.GetLongitude()),
			destination.GetUrl(),
		))
	}
	return destinations, nil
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
