package model

const (
	PartyDestinationRecommendationMaxRequestCount     = 5
	PartyDestinationRecommendationMaxDestinationCount = 5
)

type PartyDestinationRecommendation struct {
	partyID                     PartyID
	requests                    []PartyDestinationRecommendationRequest
	requestIndexByID            map[DestinationRecommendationRequestID]int
	recommendedDestinationIDSet map[DestinationID]struct{}
}

func NewPartyDestinationRecommendation(
	partyID PartyID,
	requests []PartyDestinationRecommendationRequest,
) (PartyDestinationRecommendation, error) {
	if len(requests) > PartyDestinationRecommendationMaxRequestCount {
		return PartyDestinationRecommendation{}, ErrInvalidDestinationRecommendationRequestCount
	}

	requestIndexByID := make(map[DestinationRecommendationRequestID]int, len(requests))
	recommendedDestinationIDSet := map[DestinationID]struct{}{}
	copiedRequests := make([]PartyDestinationRecommendationRequest, 0, len(requests))
	for _, request := range requests {
		if _, exists := requestIndexByID[request.ID()]; exists {
			return PartyDestinationRecommendation{}, ErrDestinationRecommendationRequestAlreadyExists
		}

		destinationIDs := request.DestinationIDs()
		for _, id := range destinationIDs {
			if _, exists := recommendedDestinationIDSet[id]; exists {
				return PartyDestinationRecommendation{}, ErrDestinationAlreadyRecommended
			}
			recommendedDestinationIDSet[id] = struct{}{}
		}

		requestIndexByID[request.ID()] = len(copiedRequests)
		copiedRequests = append(copiedRequests, request.clone())
	}

	return PartyDestinationRecommendation{
		partyID:                     partyID,
		requests:                    copiedRequests,
		requestIndexByID:            requestIndexByID,
		recommendedDestinationIDSet: recommendedDestinationIDSet,
	}, nil
}

func (r PartyDestinationRecommendation) PartyID() PartyID {
	return r.partyID
}

func (r PartyDestinationRecommendation) LastRequestedAtUnixMs() *int64 {
	if len(r.requests) == 0 {
		return nil
	}

	latest := r.requests[0].RequestedAtUnixMs()
	for _, request := range r.requests[1:] {
		if request.RequestedAtUnixMs() > latest {
			latest = request.RequestedAtUnixMs()
		}
	}
	return &latest
}

func (r PartyDestinationRecommendation) RequestCount() int {
	return len(r.requests)
}

func (r PartyDestinationRecommendation) Requests() []PartyDestinationRecommendationRequest {
	requests := make([]PartyDestinationRecommendationRequest, 0, len(r.requests))
	for _, request := range r.requests {
		requests = append(requests, request.clone())
	}
	return requests
}

func (r PartyDestinationRecommendation) RecommendedDestinationIDs() []DestinationID {
	ids := make([]DestinationID, 0)
	seen := map[DestinationID]struct{}{}
	for _, request := range r.requests {
		for _, id := range request.DestinationIDs() {
			if _, exists := seen[id]; exists {
				continue
			}
			seen[id] = struct{}{}
			ids = append(ids, id)
		}
	}
	return ids
}

func (r *PartyDestinationRecommendation) ReserveRequest(
	requestID DestinationRecommendationRequestID,
	requesterID UserID,
	requestedAtUnixMs int64,
	policy RecommendationRateLimitPolicy,
) error {
	if len(r.requests) >= PartyDestinationRecommendationMaxRequestCount {
		return ErrDestinationRecommendationRequestLimitExceeded
	}
	if _, exists := r.requestIndexByID[requestID]; exists {
		return ErrDestinationRecommendationRequestAlreadyExists
	}
	if lastRequestedAtUnixMs := r.LastRequestedAtUnixMs(); lastRequestedAtUnixMs != nil {
		// NOTE: policyを外部から注入しているのは？
		if !policy.Allows(*lastRequestedAtUnixMs, requestedAtUnixMs) {
			return ErrDestinationRecommendationRateLimited
		}
	}

	status, err := NewDestinationRecommendationRequestStatus(DestinationRecommendationRequestStatusRequested)
	if err != nil {
		return err
	}
	request, err := NewPartyDestinationRecommendationRequest(
		requestID,
		requesterID,
		requestedAtUnixMs,
		status,
		nil,
	)
	if err != nil {
		return err
	}

	r.requestIndexByID[requestID] = len(r.requests)
	r.requests = append(r.requests, request)
	return nil
}

func (r *PartyDestinationRecommendation) RecordRecommendationResult(
	requestID DestinationRecommendationRequestID,
	destinationIDs []DestinationID,
) error {
	index, err := r.findRequestedRequestIndex(requestID)
	if err != nil {
		return err
	}

	if len(destinationIDs) == 0 {
		status, err := NewDestinationRecommendationRequestStatus(DestinationRecommendationRequestStatusNoDestinationFound)
		if err != nil {
			return err
		}
		return r.replaceRequestStatus(index, status, nil)
	}

	if err := r.assertCanRecordDestinationIDs(destinationIDs); err != nil {
		return err
	}

	status, err := NewDestinationRecommendationRequestStatus(DestinationRecommendationRequestStatusSucceeded)
	if err != nil {
		return err
	}
	if err := r.replaceRequestStatus(index, status, destinationIDs); err != nil {
		return err
	}

	for _, id := range destinationIDs {
		r.recommendedDestinationIDSet[id] = struct{}{}
	}
	return nil
}

func (r *PartyDestinationRecommendation) RecordRecommendationFailure(
	requestID DestinationRecommendationRequestID,
) error {
	index, err := r.findRequestedRequestIndex(requestID)
	if err != nil {
		return err
	}

	status, err := NewDestinationRecommendationRequestStatus(DestinationRecommendationRequestStatusFailed)
	if err != nil {
		return err
	}
	return r.replaceRequestStatus(index, status, nil)
}

func (r *PartyDestinationRecommendation) findRequestedRequestIndex(
	requestID DestinationRecommendationRequestID,
) (int, error) {
	index, exists := r.requestIndexByID[requestID]
	if !exists {
		return 0, ErrDestinationRecommendationRequestNotFound
	}
	if r.requests[index].Status().Value() != DestinationRecommendationRequestStatusRequested {
		return 0, ErrDestinationRecommendationRequestAlreadyCompleted
	}
	return index, nil
}

func (r *PartyDestinationRecommendation) replaceRequestStatus(
	index int,
	status DestinationRecommendationRequestStatus,
	destinationIDs []DestinationID,
) error {
	request := r.requests[index]
	replaced, err := NewPartyDestinationRecommendationRequest(
		request.ID(),
		request.RequesterID(),
		request.RequestedAtUnixMs(),
		status,
		destinationIDs,
	)
	if err != nil {
		return err
	}

	r.requests[index] = replaced
	return nil
}

func (r *PartyDestinationRecommendation) assertCanRecordDestinationIDs(destinationIDs []DestinationID) error {
	newIDSet := make(map[DestinationID]struct{}, len(destinationIDs))
	for _, id := range destinationIDs {
		if _, exists := r.recommendedDestinationIDSet[id]; exists {
			return ErrDestinationAlreadyRecommended
		}
		if _, exists := newIDSet[id]; exists {
			return ErrDestinationAlreadyRecommended
		}
		newIDSet[id] = struct{}{}
	}
	return nil
}
