package model

const PartyTopicRecommendationTopicCount = 3

type PartyTopicRecommendation struct {
	partyID          PartyID
	requests         []PartyTopicRecommendationRequest
	requestIndexByID map[TopicRecommendationRequestID]int
}

func NewPartyTopicRecommendation(
	partyID PartyID,
	requests []PartyTopicRecommendationRequest,
) (PartyTopicRecommendation, error) {
	requestIndexByID := make(map[TopicRecommendationRequestID]int, len(requests))
	copiedRequests := make([]PartyTopicRecommendationRequest, 0, len(requests))
	for _, request := range requests {
		if _, exists := requestIndexByID[request.ID()]; exists {
			return PartyTopicRecommendation{}, ErrTopicRecommendationRequestAlreadyExists
		}

		requestIndexByID[request.ID()] = len(copiedRequests)
		copiedRequests = append(copiedRequests, request.clone())
	}

	return PartyTopicRecommendation{
		partyID:          partyID,
		requests:         copiedRequests,
		requestIndexByID: requestIndexByID,
	}, nil
}

func (r PartyTopicRecommendation) PartyID() PartyID {
	return r.partyID
}

func (r PartyTopicRecommendation) LastRequestedAtUnixMs() *int64 {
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

func (r PartyTopicRecommendation) RequestCount() int {
	return len(r.requests)
}

func (r PartyTopicRecommendation) Requests() []PartyTopicRecommendationRequest {
	requests := make([]PartyTopicRecommendationRequest, 0, len(r.requests))
	for _, request := range r.requests {
		requests = append(requests, request.clone())
	}
	return requests
}

func (r *PartyTopicRecommendation) ReserveRequest(
	requestID TopicRecommendationRequestID,
	requesterID UserID,
	requestedAtUnixMs int64,
	policy RecommendationRateLimitPolicy,
) error {
	if r.hasRequest(requestID) {
		return ErrTopicRecommendationRequestAlreadyExists
	}
	if lastRequestedAtUnixMs := r.LastRequestedAtUnixMs(); lastRequestedAtUnixMs != nil {
		if !policy.Allows(*lastRequestedAtUnixMs, requestedAtUnixMs) {
			return ErrTopicRecommendationRateLimited
		}
	}

	status, err := NewTopicRecommendationRequestStatus(TopicRecommendationRequestStatusRequested)
	if err != nil {
		return err
	}
	request, err := NewPartyTopicRecommendationRequest(
		requestID,
		requesterID,
		requestedAtUnixMs,
		status,
		0,
	)
	if err != nil {
		return err
	}

	r.appendRequest(request)
	return nil
}

func (r *PartyTopicRecommendation) RecordRecommendationResult(
	requestID TopicRecommendationRequestID,
	topics GeneratedTopics,
) error {
	index, err := r.findRequestedRequestIndex(requestID)
	if err != nil {
		return err
	}
	if topics.Count() != PartyTopicRecommendationTopicCount {
		return ErrInvalidTopicRecommendationTopicCount
	}

	status, err := NewTopicRecommendationRequestStatus(TopicRecommendationRequestStatusSucceeded)
	if err != nil {
		return err
	}
	return r.replaceRequestStatus(index, status, topics.Count())
}

func (r *PartyTopicRecommendation) RecordRecommendationFailure(
	requestID TopicRecommendationRequestID,
) error {
	index, err := r.findRequestedRequestIndex(requestID)
	if err != nil {
		return err
	}

	status, err := NewTopicRecommendationRequestStatus(TopicRecommendationRequestStatusFailed)
	if err != nil {
		return err
	}
	return r.replaceRequestStatus(index, status, 0)
}

func (r *PartyTopicRecommendation) findRequestedRequestIndex(
	requestID TopicRecommendationRequestID,
) (int, error) {
	index, exists := r.requestIndex(requestID)
	if !exists {
		return 0, ErrTopicRecommendationRequestNotFound
	}
	if r.requests[index].Status().Value() != TopicRecommendationRequestStatusRequested {
		return 0, ErrTopicRecommendationRequestAlreadyCompleted
	}
	return index, nil
}

func (r PartyTopicRecommendation) hasRequest(
	requestID TopicRecommendationRequestID,
) bool {
	_, exists := r.requestIndex(requestID)
	return exists
}

func (r PartyTopicRecommendation) requestIndex(
	requestID TopicRecommendationRequestID,
) (int, bool) {
	index, exists := r.requestIndexByID[requestID]
	return index, exists
}

func (r *PartyTopicRecommendation) appendRequest(
	request PartyTopicRecommendationRequest,
) {
	r.requestIndexByID[request.ID()] = len(r.requests)
	r.requests = append(r.requests, request)
}

func (r *PartyTopicRecommendation) replaceRequestStatus(
	index int,
	status TopicRecommendationRequestStatus,
	proposedTopicCount int,
) error {
	request := r.requests[index]
	replaced, err := NewPartyTopicRecommendationRequest(
		request.ID(),
		request.RequesterID(),
		request.RequestedAtUnixMs(),
		status,
		proposedTopicCount,
	)
	if err != nil {
		return err
	}

	r.requests[index] = replaced
	return nil
}
