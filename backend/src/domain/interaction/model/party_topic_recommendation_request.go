package model

type PartyTopicRecommendationRequest struct {
	id                 TopicRecommendationRequestID
	requesterID        UserID
	requestedAtUnixMs  int64
	status             TopicRecommendationRequestStatus
	proposedTopicCount int
}

func NewPartyTopicRecommendationRequest(
	id TopicRecommendationRequestID,
	requesterID UserID,
	requestedAtUnixMs int64,
	status TopicRecommendationRequestStatus,
	proposedTopicCount int,
) (PartyTopicRecommendationRequest, error) {
	if err := validateProposedTopicCountForStatus(status, proposedTopicCount); err != nil {
		return PartyTopicRecommendationRequest{}, err
	}

	return PartyTopicRecommendationRequest{
		id:                 id,
		requesterID:        requesterID,
		requestedAtUnixMs:  requestedAtUnixMs,
		status:             status,
		proposedTopicCount: proposedTopicCount,
	}, nil
}

func (r PartyTopicRecommendationRequest) ID() TopicRecommendationRequestID {
	return r.id
}

func (r PartyTopicRecommendationRequest) RequesterID() UserID {
	return r.requesterID
}

func (r PartyTopicRecommendationRequest) RequestedAtUnixMs() int64 {
	return r.requestedAtUnixMs
}

func (r PartyTopicRecommendationRequest) Status() TopicRecommendationRequestStatus {
	return r.status
}

func (r PartyTopicRecommendationRequest) ProposedTopicCount() int {
	return r.proposedTopicCount
}

func (r PartyTopicRecommendationRequest) clone() PartyTopicRecommendationRequest {
	return PartyTopicRecommendationRequest{
		id:                 r.id,
		requesterID:        r.requesterID,
		requestedAtUnixMs:  r.requestedAtUnixMs,
		status:             r.status,
		proposedTopicCount: r.proposedTopicCount,
	}
}

func validateProposedTopicCountForStatus(
	status TopicRecommendationRequestStatus,
	proposedTopicCount int,
) error {
	switch status.Value() {
	case TopicRecommendationRequestStatusSucceeded:
		if proposedTopicCount != PartyTopicRecommendationTopicCount {
			return ErrInvalidTopicRecommendationTopicCount
		}
	case TopicRecommendationRequestStatusRequested,
		TopicRecommendationRequestStatusFailed:
		if proposedTopicCount != 0 {
			return ErrInvalidTopicRecommendationTopicCount
		}
	}
	return nil
}
