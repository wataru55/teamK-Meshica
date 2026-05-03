package model

import (
	"errors"
	"testing"
)

func TestNewTopicRecommendationRequestStatus(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name  string
		value string
	}{
		{name: "requested", value: TopicRecommendationRequestStatusRequested},
		{name: "succeeded", value: TopicRecommendationRequestStatusSucceeded},
		{name: "failed", value: TopicRecommendationRequestStatusFailed},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			status, err := NewTopicRecommendationRequestStatus(tt.value)
			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if status.Value() != tt.value {
				t.Fatalf("expected status %q, got %q", tt.value, status.Value())
			}
		})
	}
}

func TestNewTopicRecommendationRequestStatusReturnsErrorWhenInvalid(t *testing.T) {
	t.Parallel()

	_, err := NewTopicRecommendationRequestStatus("no_topic_found")
	if !errors.Is(err, ErrInvalidTopicRecommendationRequestStatus) {
		t.Fatalf("expected error %v, got %v", ErrInvalidTopicRecommendationRequestStatus, err)
	}
}

func TestNewGeneratedTopic(t *testing.T) {
	t.Parallel()

	topic, err := NewGeneratedTopic(1, "最近ハマっているランチ")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got := topic.Rank(); got != 1 {
		t.Fatalf("expected rank %d, got %d", 1, got)
	}
	if got := topic.Name(); got != "最近ハマっているランチ" {
		t.Fatalf("expected name %q, got %q", "最近ハマっているランチ", got)
	}
}

func TestNewGeneratedTopicReturnsErrorWhenInvalid(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		rank      int32
		topicName string
	}{
		{name: "zero rank", rank: 0, topicName: "最近ハマっているランチ"},
		{name: "negative rank", rank: -1, topicName: "最近ハマっているランチ"},
		{name: "empty name", rank: 1, topicName: ""},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			_, err := NewGeneratedTopic(tt.rank, tt.topicName)
			if !errors.Is(err, ErrInvalidGeneratedTopic) {
				t.Fatalf("expected error %v, got %v", ErrInvalidGeneratedTopic, err)
			}
		})
	}
}

func TestNewGeneratedTopics(t *testing.T) {
	t.Parallel()

	topics, err := NewGeneratedTopics([]GeneratedTopic{
		mustGeneratedTopic(t, 3, "最近知って便利だったツール"),
		mustGeneratedTopic(t, 1, "最近ハマっているランチ"),
		mustGeneratedTopic(t, 2, "週末に行ってみたい場所"),
	})
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got := topics.Count(); got != PartyTopicRecommendationTopicCount {
		t.Fatalf("expected topic count %d, got %d", PartyTopicRecommendationTopicCount, got)
	}

	gotTopics := topics.Topics()
	for i, topic := range gotTopics {
		wantRank := int32(i + 1)
		if got := topic.Rank(); got != wantRank {
			t.Fatalf("expected topic at %d to have rank %d, got %d", i, wantRank, got)
		}
	}

	gotTopics[0] = mustGeneratedTopic(t, 1, "changed")
	if got := topics.Topics()[0].Name(); got != "最近ハマっているランチ" {
		t.Fatalf("expected topics to be immutable, got first topic name %q", got)
	}
}

func TestNewGeneratedTopicsRejectsTopicCountOtherThanThree(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name   string
		topics []GeneratedTopic
	}{
		{
			name: "two topics",
			topics: []GeneratedTopic{
				mustGeneratedTopic(t, 1, "最近ハマっているランチ"),
				mustGeneratedTopic(t, 2, "週末に行ってみたい場所"),
			},
		},
		{
			name: "four topics",
			topics: []GeneratedTopic{
				mustGeneratedTopic(t, 1, "最近ハマっているランチ"),
				mustGeneratedTopic(t, 2, "週末に行ってみたい場所"),
				mustGeneratedTopic(t, 3, "最近知って便利だったツール"),
				mustGeneratedTopic(t, 4, "最近買ってよかったもの"),
			},
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			_, err := NewGeneratedTopics(tt.topics)
			if !errors.Is(err, ErrInvalidTopicRecommendationTopicCount) {
				t.Fatalf("expected error %v, got %v", ErrInvalidTopicRecommendationTopicCount, err)
			}
		})
	}
}

func TestNewGeneratedTopicsRejectsInvalidRankSet(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name   string
		topics []GeneratedTopic
	}{
		{
			name: "duplicated rank",
			topics: []GeneratedTopic{
				mustGeneratedTopic(t, 1, "最近ハマっているランチ"),
				mustGeneratedTopic(t, 1, "週末に行ってみたい場所"),
				mustGeneratedTopic(t, 3, "最近知って便利だったツール"),
			},
		},
		{
			name: "rank out of proposed topic count",
			topics: []GeneratedTopic{
				mustGeneratedTopic(t, 1, "最近ハマっているランチ"),
				mustGeneratedTopic(t, 2, "週末に行ってみたい場所"),
				mustGeneratedTopic(t, 4, "最近知って便利だったツール"),
			},
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			_, err := NewGeneratedTopics(tt.topics)
			if !errors.Is(err, ErrInvalidGeneratedTopic) {
				t.Fatalf("expected error %v, got %v", ErrInvalidGeneratedTopic, err)
			}
		})
	}
}

func TestNewPartyTopicRecommendationRequestValidatesStatusAndProposedTopicCount(t *testing.T) {
	t.Parallel()

	t.Run("succeeded requires three topics", func(t *testing.T) {
		t.Parallel()

		status := mustTopicRecommendationRequestStatus(t, TopicRecommendationRequestStatusSucceeded)
		_, err := NewPartyTopicRecommendationRequest(
			NewTopicRecommendationRequestID("req-1"),
			NewUserID("user-1"),
			1_700_000_000_000,
			status,
			2,
		)
		if !errors.Is(err, ErrInvalidTopicRecommendationTopicCount) {
			t.Fatalf("expected error %v, got %v", ErrInvalidTopicRecommendationTopicCount, err)
		}
	})

	t.Run("requested cannot have proposed topics", func(t *testing.T) {
		t.Parallel()

		status := mustTopicRecommendationRequestStatus(t, TopicRecommendationRequestStatusRequested)
		_, err := NewPartyTopicRecommendationRequest(
			NewTopicRecommendationRequestID("req-1"),
			NewUserID("user-1"),
			1_700_000_000_000,
			status,
			3,
		)
		if !errors.Is(err, ErrInvalidTopicRecommendationTopicCount) {
			t.Fatalf("expected error %v, got %v", ErrInvalidTopicRecommendationTopicCount, err)
		}
	})

	t.Run("failed cannot have proposed topics", func(t *testing.T) {
		t.Parallel()

		status := mustTopicRecommendationRequestStatus(t, TopicRecommendationRequestStatusFailed)
		_, err := NewPartyTopicRecommendationRequest(
			NewTopicRecommendationRequestID("req-1"),
			NewUserID("user-1"),
			1_700_000_000_000,
			status,
			3,
		)
		if !errors.Is(err, ErrInvalidTopicRecommendationTopicCount) {
			t.Fatalf("expected error %v, got %v", ErrInvalidTopicRecommendationTopicCount, err)
		}
	})
}

func TestPartyTopicRecommendationReserveRequestAllowsFirstRequest(t *testing.T) {
	t.Parallel()

	recommendation := mustPartyTopicRecommendation(t, nil)

	err := recommendation.ReserveRequest(
		NewTopicRecommendationRequestID("req-1"),
		NewUserID("user-1"),
		1_700_000_000_000,
		NewRecommendationRateLimitPolicy(60_000),
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if got := recommendation.RequestCount(); got != 1 {
		t.Fatalf("expected request count %d, got %d", 1, got)
	}
	gotLastRequestedAt := recommendation.LastRequestedAtUnixMs()
	if gotLastRequestedAt == nil {
		t.Fatal("expected last requested at to be present")
	}
	if *gotLastRequestedAt != 1_700_000_000_000 {
		t.Fatalf("expected last requested at %d, got %d", 1_700_000_000_000, *gotLastRequestedAt)
	}

	requests := recommendation.Requests()
	if got := len(requests); got != 1 {
		t.Fatalf("expected %d requests, got %d", 1, got)
	}
	if got := requests[0].Status().Value(); got != TopicRecommendationRequestStatusRequested {
		t.Fatalf("expected status %q, got %q", TopicRecommendationRequestStatusRequested, got)
	}
	if got := requests[0].ProposedTopicCount(); got != 0 {
		t.Fatalf("expected proposed topic count %d, got %d", 0, got)
	}
}

func TestPartyTopicRecommendationReserveRequestRejectsInsideInterval(t *testing.T) {
	t.Parallel()

	request := mustPartyTopicRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		TopicRecommendationRequestStatusFailed,
		0,
	)
	recommendation := mustPartyTopicRecommendation(t, []PartyTopicRecommendationRequest{request})

	err := recommendation.ReserveRequest(
		NewTopicRecommendationRequestID("req-2"),
		NewUserID("user-2"),
		1_700_000_059_999,
		NewRecommendationRateLimitPolicy(60_000),
	)
	if !errors.Is(err, ErrTopicRecommendationRateLimited) {
		t.Fatalf("expected error %v, got %v", ErrTopicRecommendationRateLimited, err)
	}
	if got := recommendation.RequestCount(); got != 1 {
		t.Fatalf("expected request count to remain %d, got %d", 1, got)
	}
}

func TestPartyTopicRecommendationReserveRequestAllowsAtIntervalBoundary(t *testing.T) {
	t.Parallel()

	request := mustPartyTopicRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		TopicRecommendationRequestStatusFailed,
		0,
	)
	recommendation := mustPartyTopicRecommendation(t, []PartyTopicRecommendationRequest{request})

	err := recommendation.ReserveRequest(
		NewTopicRecommendationRequestID("req-2"),
		NewUserID("user-2"),
		1_700_000_060_000,
		NewRecommendationRateLimitPolicy(60_000),
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got := recommendation.RequestCount(); got != 2 {
		t.Fatalf("expected request count %d, got %d", 2, got)
	}
}

func TestPartyTopicRecommendationReserveRequestHasNoTotalRequestLimit(t *testing.T) {
	t.Parallel()

	recommendation := mustPartyTopicRecommendation(t, []PartyTopicRecommendationRequest{
		mustPartyTopicRecommendationRequest(t, "req-1", "user-1", 1_700_000_000_000, TopicRecommendationRequestStatusFailed, 0),
		mustPartyTopicRecommendationRequest(t, "req-2", "user-1", 1_700_000_060_000, TopicRecommendationRequestStatusFailed, 0),
		mustPartyTopicRecommendationRequest(t, "req-3", "user-1", 1_700_000_120_000, TopicRecommendationRequestStatusFailed, 0),
		mustPartyTopicRecommendationRequest(t, "req-4", "user-1", 1_700_000_180_000, TopicRecommendationRequestStatusFailed, 0),
		mustPartyTopicRecommendationRequest(t, "req-5", "user-1", 1_700_000_240_000, TopicRecommendationRequestStatusFailed, 0),
	})

	err := recommendation.ReserveRequest(
		NewTopicRecommendationRequestID("req-6"),
		NewUserID("user-1"),
		1_700_000_300_000,
		NewRecommendationRateLimitPolicy(60_000),
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got := recommendation.RequestCount(); got != 6 {
		t.Fatalf("expected request count %d, got %d", 6, got)
	}
}

func TestPartyTopicRecommendationRecordRecommendationResult(t *testing.T) {
	t.Parallel()

	request := mustPartyTopicRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		TopicRecommendationRequestStatusRequested,
		0,
	)
	recommendation := mustPartyTopicRecommendation(t, []PartyTopicRecommendationRequest{request})

	err := recommendation.RecordRecommendationResult(
		NewTopicRecommendationRequestID("req-1"),
		mustGeneratedTopics(t, []GeneratedTopic{
			mustGeneratedTopic(t, 1, "最近ハマっているランチ"),
			mustGeneratedTopic(t, 2, "週末に行ってみたい場所"),
			mustGeneratedTopic(t, 3, "最近知って便利だったツール"),
		}),
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	requests := recommendation.Requests()
	if got := requests[0].Status().Value(); got != TopicRecommendationRequestStatusSucceeded {
		t.Fatalf("expected status %q, got %q", TopicRecommendationRequestStatusSucceeded, got)
	}
	if got := requests[0].ProposedTopicCount(); got != PartyTopicRecommendationTopicCount {
		t.Fatalf("expected proposed topic count %d, got %d", PartyTopicRecommendationTopicCount, got)
	}
}

func TestPartyTopicRecommendationRecordRecommendationResultRejectsZeroValueGeneratedTopics(t *testing.T) {
	t.Parallel()

	request := mustPartyTopicRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		TopicRecommendationRequestStatusRequested,
		0,
	)
	recommendation := mustPartyTopicRecommendation(t, []PartyTopicRecommendationRequest{request})

	err := recommendation.RecordRecommendationResult(NewTopicRecommendationRequestID("req-1"), GeneratedTopics{})
	if !errors.Is(err, ErrInvalidTopicRecommendationTopicCount) {
		t.Fatalf("expected error %v, got %v", ErrInvalidTopicRecommendationTopicCount, err)
	}

	requests := recommendation.Requests()
	if got := requests[0].Status().Value(); got != TopicRecommendationRequestStatusRequested {
		t.Fatalf("expected status to remain %q, got %q", TopicRecommendationRequestStatusRequested, got)
	}
	if got := requests[0].ProposedTopicCount(); got != 0 {
		t.Fatalf("expected proposed topic count %d, got %d", 0, got)
	}
}

func TestPartyTopicRecommendationRecordRecommendationResultAllowsDuplicatedTopics(t *testing.T) {
	t.Parallel()

	request := mustPartyTopicRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		TopicRecommendationRequestStatusRequested,
		0,
	)
	recommendation := mustPartyTopicRecommendation(t, []PartyTopicRecommendationRequest{request})

	err := recommendation.RecordRecommendationResult(
		NewTopicRecommendationRequestID("req-1"),
		mustGeneratedTopics(t, []GeneratedTopic{
			mustGeneratedTopic(t, 1, "最近ハマっているランチ"),
			mustGeneratedTopic(t, 2, "最近ハマっているランチ"),
			mustGeneratedTopic(t, 3, "最近ハマっているランチ"),
		}),
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
}

func TestPartyTopicRecommendationRecordRecommendationFailure(t *testing.T) {
	t.Parallel()

	request := mustPartyTopicRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		TopicRecommendationRequestStatusRequested,
		0,
	)
	recommendation := mustPartyTopicRecommendation(t, []PartyTopicRecommendationRequest{request})

	err := recommendation.RecordRecommendationFailure(NewTopicRecommendationRequestID("req-1"))
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	requests := recommendation.Requests()
	if got := requests[0].Status().Value(); got != TopicRecommendationRequestStatusFailed {
		t.Fatalf("expected status %q, got %q", TopicRecommendationRequestStatusFailed, got)
	}
	if got := requests[0].ProposedTopicCount(); got != 0 {
		t.Fatalf("expected proposed topic count %d, got %d", 0, got)
	}
}

func TestPartyTopicRecommendationRejectsCompletingUnknownOrCompletedRequest(t *testing.T) {
	t.Parallel()

	request := mustPartyTopicRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		TopicRecommendationRequestStatusFailed,
		0,
	)
	recommendation := mustPartyTopicRecommendation(t, []PartyTopicRecommendationRequest{request})

	err := recommendation.RecordRecommendationResult(
		NewTopicRecommendationRequestID("req-x"),
		mustGeneratedTopics(t, []GeneratedTopic{
			mustGeneratedTopic(t, 1, "最近ハマっているランチ"),
			mustGeneratedTopic(t, 2, "週末に行ってみたい場所"),
			mustGeneratedTopic(t, 3, "最近知って便利だったツール"),
		}),
	)
	if !errors.Is(err, ErrTopicRecommendationRequestNotFound) {
		t.Fatalf("expected error %v, got %v", ErrTopicRecommendationRequestNotFound, err)
	}

	err = recommendation.RecordRecommendationFailure(NewTopicRecommendationRequestID("req-1"))
	if !errors.Is(err, ErrTopicRecommendationRequestAlreadyCompleted) {
		t.Fatalf("expected error %v, got %v", ErrTopicRecommendationRequestAlreadyCompleted, err)
	}
}

func TestNewPartyTopicRecommendationRejectsDuplicatedRequestID(t *testing.T) {
	t.Parallel()

	requests := []PartyTopicRecommendationRequest{
		mustPartyTopicRecommendationRequest(t, "req-1", "user-1", 1, TopicRecommendationRequestStatusFailed, 0),
		mustPartyTopicRecommendationRequest(t, "req-1", "user-2", 2, TopicRecommendationRequestStatusFailed, 0),
	}
	_, err := NewPartyTopicRecommendation(NewPartyID("party-1"), requests)
	if !errors.Is(err, ErrTopicRecommendationRequestAlreadyExists) {
		t.Fatalf("expected error %v, got %v", ErrTopicRecommendationRequestAlreadyExists, err)
	}
}

func mustTopicRecommendationRequestStatus(t *testing.T, value string) TopicRecommendationRequestStatus {
	t.Helper()

	status, err := NewTopicRecommendationRequestStatus(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return status
}

func mustGeneratedTopic(t *testing.T, rank int32, name string) GeneratedTopic {
	t.Helper()

	topic, err := NewGeneratedTopic(rank, name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return topic
}

func mustGeneratedTopics(t *testing.T, topics []GeneratedTopic) GeneratedTopics {
	t.Helper()

	generatedTopics, err := NewGeneratedTopics(topics)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return generatedTopics
}

func mustPartyTopicRecommendationRequest(
	t *testing.T,
	id string,
	requesterID string,
	requestedAtUnixMs int64,
	statusValue string,
	proposedTopicCount int,
) PartyTopicRecommendationRequest {
	t.Helper()

	request, err := NewPartyTopicRecommendationRequest(
		NewTopicRecommendationRequestID(id),
		NewUserID(requesterID),
		requestedAtUnixMs,
		mustTopicRecommendationRequestStatus(t, statusValue),
		proposedTopicCount,
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return request
}

func mustPartyTopicRecommendation(
	t *testing.T,
	requests []PartyTopicRecommendationRequest,
) PartyTopicRecommendation {
	t.Helper()

	recommendation, err := NewPartyTopicRecommendation(NewPartyID("party-1"), requests)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return recommendation
}
