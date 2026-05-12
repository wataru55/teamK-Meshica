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
			interactionmodel.NewDestination(
				interactionmodel.NewDestinationID("shibuya-sky"),
				"Shibuya Sky",
				35.6584,
				139.7020,
				"https://maps.google.com/?cid=10662613664951522206&g_mp=Cilnb29nbGUubWFwcy5wbGFjZXMudjEuUGxhY2VzLlNlYXJjaE5lYXJieRACGAQgAA",
				stringPtr("https://placehold.co/1200x630/png?text=Shibuya+Sky"),
			),
			interactionmodel.NewDestination(
				interactionmodel.NewDestinationID("yoyogi-park"),
				"Yoyogi Park",
				35.6717,
				139.6949,
				"https://maps.google.com/?cid=895141848775460967&g_mp=Cilnb29nbGUubWFwcy5wbGFjZXMudjEuUGxhY2VzLlNlYXJjaE5lYXJieRACGAQgAA",
				stringPtr("https://placehold.co/1200x630/png?text=Yoyogi+Park"),
			),
			interactionmodel.NewDestination(
				interactionmodel.NewDestinationID("omotesando-hills"),
				"Omotesando Hills",
				35.6672,
				139.7086,
				"https://maps.google.com/?cid=14149537846526379260&g_mp=Cilnb29nbGUubWFwcy5wbGFjZXMudjEuUGxhY2VzLlNlYXJjaE5lYXJieRACGAQgAA",
				stringPtr("https://placehold.co/1200x630/png?text=Omotesando+Hills"),
			),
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
			"image_url", destination.ImageURL(),
		)
		destinations = append(destinations, destination)
	}
	logger.Info("mock destination recommender returned", "destination_count", len(destinations))
	return destinations, nil
}

func stringPtr(value string) *string {
	return &value
}
