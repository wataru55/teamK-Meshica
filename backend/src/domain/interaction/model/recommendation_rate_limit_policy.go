package model

type RecommendationRateLimitPolicy struct {
	intervalUnixMs int64
}

func NewRecommendationRateLimitPolicy(intervalUnixMs int64) RecommendationRateLimitPolicy {
	return RecommendationRateLimitPolicy{intervalUnixMs: intervalUnixMs}
}

func (p RecommendationRateLimitPolicy) Allows(lastRequestedAtUnixMs int64, requestedAtUnixMs int64) bool {
	return requestedAtUnixMs-lastRequestedAtUnixMs >= p.intervalUnixMs
}

func (p RecommendationRateLimitPolicy) CanRequest(
	lastRequest *DestinationRecommendationRequest,
	requestedAtUnixMs int64,
) bool {
	if lastRequest == nil {
		return true
	}
	return p.Allows(lastRequest.RequestedAtUnixMs(), requestedAtUnixMs)
}
