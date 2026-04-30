package model

type DestinationRecommendationRequest struct {
	id                DestinationRecommendationRequestID
	partyID           PartyID
	requesterID       UserID
	requestedAtUnixMs int64
	outcome           DestinationRecommendationOutcome
}

func NewDestinationRecommendationRequest(
	id DestinationRecommendationRequestID,
	partyID PartyID,
	requesterID UserID,
	requestedAtUnixMs int64,
	outcome DestinationRecommendationOutcome,
) DestinationRecommendationRequest {
	return DestinationRecommendationRequest{
		id:                id,
		partyID:           partyID,
		requesterID:       requesterID,
		requestedAtUnixMs: requestedAtUnixMs,
		outcome:           outcome,
	}
}

func (r DestinationRecommendationRequest) ID() DestinationRecommendationRequestID {
	return r.id
}

func (r DestinationRecommendationRequest) PartyID() PartyID {
	return r.partyID
}

func (r DestinationRecommendationRequest) RequesterID() UserID {
	return r.requesterID
}

func (r DestinationRecommendationRequest) RequestedAtUnixMs() int64 {
	return r.requestedAtUnixMs
}

func (r DestinationRecommendationRequest) Outcome() DestinationRecommendationOutcome {
	return r.outcome
}
