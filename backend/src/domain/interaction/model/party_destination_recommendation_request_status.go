package model

type DestinationRecommendationRequestStatus struct {
	value string
}

const (
	DestinationRecommendationRequestStatusRequested          = "requested"
	DestinationRecommendationRequestStatusSucceeded          = "succeeded"
	DestinationRecommendationRequestStatusNoDestinationFound = "no_destination_found"
	DestinationRecommendationRequestStatusFailed             = "failed"
)

func NewDestinationRecommendationRequestStatus(value string) (DestinationRecommendationRequestStatus, error) {
	switch value {
	case DestinationRecommendationRequestStatusRequested,
		DestinationRecommendationRequestStatusSucceeded,
		DestinationRecommendationRequestStatusNoDestinationFound,
		DestinationRecommendationRequestStatusFailed:
		return DestinationRecommendationRequestStatus{value: value}, nil
	default:
		return DestinationRecommendationRequestStatus{}, ErrInvalidDestinationRecommendationRequestStatus
	}
}

func (s DestinationRecommendationRequestStatus) Value() string {
	return s.value
}
