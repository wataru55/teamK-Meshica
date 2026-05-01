package model

type PartyDestinationRecommendationRequest struct {
	id                DestinationRecommendationRequestID
	requesterID       UserID
	requestedAtUnixMs int64
	status            DestinationRecommendationRequestStatus
	destinationIDs    []DestinationID
}

func NewPartyDestinationRecommendationRequest(
	id DestinationRecommendationRequestID,
	requesterID UserID,
	requestedAtUnixMs int64,
	status DestinationRecommendationRequestStatus,
	destinationIDs []DestinationID,
) (PartyDestinationRecommendationRequest, error) {
	if err := validateDestinationIDsForStatus(status, destinationIDs); err != nil {
		return PartyDestinationRecommendationRequest{}, err
	}

	return PartyDestinationRecommendationRequest{
		id:                id,
		requesterID:       requesterID,
		requestedAtUnixMs: requestedAtUnixMs,
		status:            status,
		destinationIDs:    copyDestinationIDs(destinationIDs),
	}, nil
}

func (r PartyDestinationRecommendationRequest) ID() DestinationRecommendationRequestID {
	return r.id
}

func (r PartyDestinationRecommendationRequest) RequesterID() UserID {
	return r.requesterID
}

func (r PartyDestinationRecommendationRequest) RequestedAtUnixMs() int64 {
	return r.requestedAtUnixMs
}

func (r PartyDestinationRecommendationRequest) Status() DestinationRecommendationRequestStatus {
	return r.status
}

func (r PartyDestinationRecommendationRequest) DestinationIDs() []DestinationID {
	return copyDestinationIDs(r.destinationIDs)
}

func (r PartyDestinationRecommendationRequest) clone() PartyDestinationRecommendationRequest {
	return PartyDestinationRecommendationRequest{
		id:                r.id,
		requesterID:       r.requesterID,
		requestedAtUnixMs: r.requestedAtUnixMs,
		status:            r.status,
		destinationIDs:    copyDestinationIDs(r.destinationIDs),
	}
}

func validateDestinationIDsForStatus(
	status DestinationRecommendationRequestStatus,
	destinationIDs []DestinationID,
) error {
	switch status.Value() {
	case DestinationRecommendationRequestStatusSucceeded:
		if len(destinationIDs) == 0 {
			return ErrInvalidDestinationRecommendationDestinations
		}
	case DestinationRecommendationRequestStatusRequested,
		DestinationRecommendationRequestStatusNoDestinationFound,
		DestinationRecommendationRequestStatusFailed:
		if len(destinationIDs) != 0 {
			return ErrInvalidDestinationRecommendationDestinations
		}
	}
	return nil
}

func copyDestinationIDs(destinationIDs []DestinationID) []DestinationID {
	copied := make([]DestinationID, len(destinationIDs))
	copy(copied, destinationIDs)
	return copied
}
