package ml

import (
	"context"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

type MockDestinationRecommender struct {
	destinations []interactionmodel.Destination
}

func NewMockDestinationRecommender() *MockDestinationRecommender {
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
	blacklist := make(map[interactionmodel.DestinationID]struct{}, len(input.BlacklistDestinationIDs))
	for _, id := range input.BlacklistDestinationIDs {
		blacklist[id] = struct{}{}
	}

	destinations := make([]interactionmodel.Destination, 0, len(r.destinations))
	for _, destination := range r.destinations {
		if _, excluded := blacklist[destination.ID()]; excluded {
			continue
		}
		destinations = append(destinations, destination)
	}
	return destinations, nil
}
