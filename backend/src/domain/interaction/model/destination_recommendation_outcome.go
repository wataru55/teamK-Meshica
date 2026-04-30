package model

type DestinationRecommendationOutcome struct {
	value string
}

const (
	DestinationRecommendationOutcomeSucceeded          = "succeeded"
	DestinationRecommendationOutcomeNoDestinationFound = "no_destination_found"
	DestinationRecommendationOutcomeRateLimited        = "rate_limited"
	DestinationRecommendationOutcomeFailed             = "failed"
)

func NewDestinationRecommendationOutcome(value string) (DestinationRecommendationOutcome, error) {
	switch value {
	case DestinationRecommendationOutcomeSucceeded,
		DestinationRecommendationOutcomeNoDestinationFound,
		DestinationRecommendationOutcomeRateLimited,
		DestinationRecommendationOutcomeFailed:
		return DestinationRecommendationOutcome{value: value}, nil
	default:
		return DestinationRecommendationOutcome{}, ErrInvalidDestinationRecommendationOutcome
	}
}

func (o DestinationRecommendationOutcome) Value() string {
	return o.value
}
