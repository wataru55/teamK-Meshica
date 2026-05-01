package ml

import (
	"context"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type MockDestinationRecommender struct {
	destinations []interactionmodel.Destination
}

func NewMockDestinationRecommender() *MockDestinationRecommender {
	return &MockDestinationRecommender{
		destinations: []interactionmodel.Destination{
			interactionmodel.NewDestination(interactionmodel.NewDestinationID("shibuya-sky"), "Shibuya Sky", "https://www.shibuya-scramble-square.com/sky/"),
			interactionmodel.NewDestination(interactionmodel.NewDestinationID("yoyogi-park"), "Yoyogi Park", "https://www.tokyo-park.or.jp/park/yoyogi/"),
			interactionmodel.NewDestination(interactionmodel.NewDestinationID("omotesando-hills"), "Omotesando Hills", "https://www.omotesandohills.com/"),
		},
	}
}

func (r *MockDestinationRecommender) Recommend(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	requesterID interactionmodel.UserID,
) ([]interactionmodel.Destination, error) {
	destinations := make([]interactionmodel.Destination, len(r.destinations))
	copy(destinations, r.destinations)
	return destinations, nil
}
