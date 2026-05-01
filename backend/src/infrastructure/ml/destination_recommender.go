package ml

import (
	"context"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	destinationrecommenderv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/internal/gen/destination_recommender/v1"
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
	partyID interactionmodel.PartyID,
	requesterID interactionmodel.UserID,
) ([]interactionmodel.Destination, error) {
	resp, err := r.client.GetDestinationRecommendation(ctx, &destinationrecommenderv1.GetDestinationRecommendationRequest{
		PartyId:             partyID.Value(),
		MaxDestinationCount: 5,
	})
	if err != nil {
		return nil, err
	}

	destinations := make([]interactionmodel.Destination, 0, len(resp.GetDestinations()))
	for _, destination := range resp.GetDestinations() {
		destinations = append(destinations, interactionmodel.NewDestination(
			interactionmodel.NewDestinationID(destination.GetId().GetValue()),
			destination.GetName(),
			destination.GetUrl(),
		))
	}
	return destinations, nil
}
