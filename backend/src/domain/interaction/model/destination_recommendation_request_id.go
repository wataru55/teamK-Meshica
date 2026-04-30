package model

type DestinationRecommendationRequestID struct {
	value string
}

func NewDestinationRecommendationRequestID(value string) DestinationRecommendationRequestID {
	return DestinationRecommendationRequestID{value: value}
}

func (id DestinationRecommendationRequestID) Value() string {
	return id.value
}
