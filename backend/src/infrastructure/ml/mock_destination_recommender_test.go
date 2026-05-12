package ml

import (
	"context"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

func TestMockDestinationRecommenderReturnsImageURL(t *testing.T) {
	t.Parallel()

	recommender := NewMockDestinationRecommender()
	destinations, err := recommender.Recommend(context.Background(), usecase.DestinationRecommendationInput{
		PartyID:             interactionmodel.NewPartyID("party-1"),
		RequesterID:         interactionmodel.NewUserID("user-1"),
		MaxDestinationCount: interactionmodel.PartyDestinationRecommendationMaxDestinationCount,
	})
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if len(destinations) == 0 {
		t.Fatal("expected destinations")
	}
	if destinations[0].ImageURL() == nil || *destinations[0].ImageURL() == "" {
		t.Fatal("expected destination image url")
	}
}
