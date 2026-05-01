package ml

import (
	"context"
	"log/slog"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

type MockDestinationRecommender struct {
	destinations []interactionmodel.Destination
}

func NewMockDestinationRecommender() *MockDestinationRecommender {
	slog.Info("creating mock destination recommender", "component", "mock_destination_recommender")
	return &MockDestinationRecommender{
		destinations: []interactionmodel.Destination{
			interactionmodel.NewDestination(interactionmodel.NewDestinationID("shibuya-sky"), "Shibuya Sky", 35.6584, 139.7020, "https://www.shibuya-scramble-square.com/sky/"),
			interactionmodel.NewDestination(interactionmodel.NewDestinationID("yoyogi-park"), "Yoyogi Park", 35.6717, 139.6949, "https://www.tokyo-park.or.jp/park/yoyogi/"),
			interactionmodel.NewDestination(interactionmodel.NewDestinationID("omotesando-hills"), "Omotesando Hills", 35.6672, 139.7086, "https://www.omotesandohills.com/"),
		},
	}
}

func (r *MockDestinationRecommender) Recommend(
	ctx context.Context,
	input usecase.DestinationRecommendationInput,
) ([]interactionmodel.Destination, error) {
	logger := slog.With(
		"component", "mock_destination_recommender",
		"party_id", input.PartyID.Value(),
		"requester_id", input.RequesterID.Value(),
		"max_destination_count", input.MaxDestinationCount,
		"blacklist_destination_ids", destinationIDValues(input.BlacklistDestinationIDs),
	)
	logger.Info("mock destination recommender called")

	blacklist := make(map[interactionmodel.DestinationID]struct{}, len(input.BlacklistDestinationIDs))
	for _, id := range input.BlacklistDestinationIDs {
		blacklist[id] = struct{}{}
	}

	destinations := make([]interactionmodel.Destination, 0, len(r.destinations))
	for _, destination := range r.destinations {
		if _, excluded := blacklist[destination.ID()]; excluded {
			logger.Info("mock destination excluded by blacklist", "destination_id", destination.ID().Value())
			continue
		}
		logger.Info(
			"mock destination selected",
			"destination_id", destination.ID().Value(),
			"name", destination.Name(),
			"url", destination.URL(),
		)
		destinations = append(destinations, destination)
	}
	logger.Info("mock destination recommender returned", "destination_count", len(destinations))
	return destinations, nil
}
