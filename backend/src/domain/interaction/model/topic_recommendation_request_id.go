package model

type TopicRecommendationRequestID struct {
	value string
}

func NewTopicRecommendationRequestID(value string) TopicRecommendationRequestID {
	return TopicRecommendationRequestID{value: value}
}

func (id TopicRecommendationRequestID) Value() string {
	return id.value
}
