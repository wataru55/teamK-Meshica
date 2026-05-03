package model

type TopicRecommendationRequestStatus struct {
	value string
}

const (
	TopicRecommendationRequestStatusRequested = "requested"
	TopicRecommendationRequestStatusSucceeded = "succeeded"
	TopicRecommendationRequestStatusFailed    = "failed"
)

func NewTopicRecommendationRequestStatus(value string) (TopicRecommendationRequestStatus, error) {
	switch value {
	case TopicRecommendationRequestStatusRequested,
		TopicRecommendationRequestStatusSucceeded,
		TopicRecommendationRequestStatusFailed:
		return TopicRecommendationRequestStatus{value: value}, nil
	default:
		return TopicRecommendationRequestStatus{}, ErrInvalidTopicRecommendationRequestStatus
	}
}

func (s TopicRecommendationRequestStatus) Value() string {
	return s.value
}
