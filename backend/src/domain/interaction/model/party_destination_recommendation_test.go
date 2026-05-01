package model

import (
	"errors"
	"testing"
)

func TestNewDestinationRecommendationRequestStatus(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name  string
		value string
	}{
		{name: "requested", value: DestinationRecommendationRequestStatusRequested},
		{name: "succeeded", value: DestinationRecommendationRequestStatusSucceeded},
		{name: "no destination found", value: DestinationRecommendationRequestStatusNoDestinationFound},
		{name: "failed", value: DestinationRecommendationRequestStatusFailed},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			status, err := NewDestinationRecommendationRequestStatus(tt.value)
			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if status.Value() != tt.value {
				t.Fatalf("expected status %q, got %q", tt.value, status.Value())
			}
		})
	}
}

func TestNewDestinationRecommendationRequestStatusReturnsErrorWhenInvalid(t *testing.T) {
	t.Parallel()

	_, err := NewDestinationRecommendationRequestStatus("processing")
	if !errors.Is(err, ErrInvalidDestinationRecommendationRequestStatus) {
		t.Fatalf("expected error %v, got %v", ErrInvalidDestinationRecommendationRequestStatus, err)
	}
}

func TestNewPartyDestinationRecommendationRequestValidatesStatusAndDestinations(t *testing.T) {
	t.Parallel()

	t.Run("succeeded requires destinations", func(t *testing.T) {
		t.Parallel()

		status := mustDestinationRecommendationRequestStatus(t, DestinationRecommendationRequestStatusSucceeded)
		_, err := NewPartyDestinationRecommendationRequest(
			NewDestinationRecommendationRequestID("req-1"),
			NewUserID("user-1"),
			1_700_000_000_000,
			status,
			nil,
		)
		if !errors.Is(err, ErrInvalidDestinationRecommendationDestinations) {
			t.Fatalf("expected error %v, got %v", ErrInvalidDestinationRecommendationDestinations, err)
		}
	})

	t.Run("no destination found keeps destination ids empty", func(t *testing.T) {
		t.Parallel()

		status := mustDestinationRecommendationRequestStatus(t, DestinationRecommendationRequestStatusNoDestinationFound)
		request, err := NewPartyDestinationRecommendationRequest(
			NewDestinationRecommendationRequestID("req-1"),
			NewUserID("user-1"),
			1_700_000_000_000,
			status,
			nil,
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if len(request.DestinationIDs()) != 0 {
			t.Fatal("expected destination ids to be empty")
		}
	})

	t.Run("requested cannot have destination ids", func(t *testing.T) {
		t.Parallel()

		status := mustDestinationRecommendationRequestStatus(t, DestinationRecommendationRequestStatusRequested)
		_, err := NewPartyDestinationRecommendationRequest(
			NewDestinationRecommendationRequestID("req-1"),
			NewUserID("user-1"),
			1_700_000_000_000,
			status,
			[]DestinationID{NewDestinationID("dest-a")},
		)
		if !errors.Is(err, ErrInvalidDestinationRecommendationDestinations) {
			t.Fatalf("expected error %v, got %v", ErrInvalidDestinationRecommendationDestinations, err)
		}
	})
}

func TestPartyDestinationRecommendationReserveRequestAllowsFirstRequest(t *testing.T) {
	t.Parallel()

	recommendation := mustPartyDestinationRecommendation(t, nil)

	err := recommendation.ReserveRequest(
		NewDestinationRecommendationRequestID("req-1"),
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
	if got := requests[0].Status().Value(); got != DestinationRecommendationRequestStatusRequested {
		t.Fatalf("expected status %q, got %q", DestinationRecommendationRequestStatusRequested, got)
	}
}

func TestPartyDestinationRecommendationReserveRequestRejectsInsideInterval(t *testing.T) {
	t.Parallel()

	request := mustPartyDestinationRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		DestinationRecommendationRequestStatusNoDestinationFound,
		nil,
	)
	recommendation := mustPartyDestinationRecommendation(t, []PartyDestinationRecommendationRequest{request})

	err := recommendation.ReserveRequest(
		NewDestinationRecommendationRequestID("req-2"),
		NewUserID("user-2"),
		1_700_000_059_999,
		NewRecommendationRateLimitPolicy(60_000),
	)
	if !errors.Is(err, ErrDestinationRecommendationRateLimited) {
		t.Fatalf("expected error %v, got %v", ErrDestinationRecommendationRateLimited, err)
	}
	if got := recommendation.RequestCount(); got != 1 {
		t.Fatalf("expected request count to remain %d, got %d", 1, got)
	}
}

func TestPartyDestinationRecommendationReserveRequestAllowsAtIntervalBoundary(t *testing.T) {
	t.Parallel()

	request := mustPartyDestinationRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		DestinationRecommendationRequestStatusFailed,
		nil,
	)
	recommendation := mustPartyDestinationRecommendation(t, []PartyDestinationRecommendationRequest{request})

	err := recommendation.ReserveRequest(
		NewDestinationRecommendationRequestID("req-2"),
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

func TestPartyDestinationRecommendationReserveRequestRejectsAfterFifthRequest(t *testing.T) {
	t.Parallel()

	recommendation := mustPartyDestinationRecommendation(t, []PartyDestinationRecommendationRequest{
		mustPartyDestinationRecommendationRequest(t, "req-1", "user-1", 1_700_000_000_000, DestinationRecommendationRequestStatusFailed, nil),
		mustPartyDestinationRecommendationRequest(t, "req-2", "user-1", 1_700_000_060_000, DestinationRecommendationRequestStatusFailed, nil),
		mustPartyDestinationRecommendationRequest(t, "req-3", "user-1", 1_700_000_120_000, DestinationRecommendationRequestStatusFailed, nil),
		mustPartyDestinationRecommendationRequest(t, "req-4", "user-1", 1_700_000_180_000, DestinationRecommendationRequestStatusFailed, nil),
		mustPartyDestinationRecommendationRequest(t, "req-5", "user-1", 1_700_000_240_000, DestinationRecommendationRequestStatusFailed, nil),
	})

	err := recommendation.ReserveRequest(
		NewDestinationRecommendationRequestID("req-6"),
		NewUserID("user-1"),
		1_700_000_300_000,
		NewRecommendationRateLimitPolicy(60_000),
	)
	if !errors.Is(err, ErrDestinationRecommendationRequestLimitExceeded) {
		t.Fatalf("expected error %v, got %v", ErrDestinationRecommendationRequestLimitExceeded, err)
	}
}

func TestPartyDestinationRecommendationRecordRecommendationResult(t *testing.T) {
	t.Parallel()

	request := mustPartyDestinationRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		DestinationRecommendationRequestStatusRequested,
		nil,
	)
	recommendation := mustPartyDestinationRecommendation(t, []PartyDestinationRecommendationRequest{request})

	err := recommendation.RecordRecommendationResult(
		NewDestinationRecommendationRequestID("req-1"),
		[]DestinationID{
			NewDestinationID("dest-a"),
			NewDestinationID("dest-b"),
		},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	requests := recommendation.Requests()
	if got := requests[0].Status().Value(); got != DestinationRecommendationRequestStatusSucceeded {
		t.Fatalf("expected status %q, got %q", DestinationRecommendationRequestStatusSucceeded, got)
	}
	assertDestinationIDs(t, recommendation.RecommendedDestinationIDs(), []DestinationID{NewDestinationID("dest-a"), NewDestinationID("dest-b")})
}

func TestPartyDestinationRecommendationRecordRecommendationResultAllowsNoDestinationFound(t *testing.T) {
	t.Parallel()

	request := mustPartyDestinationRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		DestinationRecommendationRequestStatusRequested,
		nil,
	)
	recommendation := mustPartyDestinationRecommendation(t, []PartyDestinationRecommendationRequest{request})

	err := recommendation.RecordRecommendationResult(NewDestinationRecommendationRequestID("req-1"), nil)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	requests := recommendation.Requests()
	if got := requests[0].Status().Value(); got != DestinationRecommendationRequestStatusNoDestinationFound {
		t.Fatalf("expected status %q, got %q", DestinationRecommendationRequestStatusNoDestinationFound, got)
	}
	if len(requests[0].DestinationIDs()) != 0 {
		t.Fatal("expected destination ids to be empty")
	}
	assertDestinationIDs(t, recommendation.RecommendedDestinationIDs(), nil)
}

func TestPartyDestinationRecommendationRecordRecommendationResultRejectsAlreadyRecommendedDestination(t *testing.T) {
	t.Parallel()

	completedRequest := mustPartyDestinationRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		DestinationRecommendationRequestStatusSucceeded,
		[]DestinationID{NewDestinationID("dest-a")},
	)
	requestedRequest := mustPartyDestinationRecommendationRequest(
		t,
		"req-2",
		"user-2",
		1_700_000_060_000,
		DestinationRecommendationRequestStatusRequested,
		nil,
	)
	recommendation := mustPartyDestinationRecommendation(
		t,
		[]PartyDestinationRecommendationRequest{completedRequest, requestedRequest},
	)

	err := recommendation.RecordRecommendationResult(
		NewDestinationRecommendationRequestID("req-2"),
		[]DestinationID{
			NewDestinationID("dest-b"),
			NewDestinationID("dest-a"),
		},
	)
	if !errors.Is(err, ErrDestinationAlreadyRecommended) {
		t.Fatalf("expected error %v, got %v", ErrDestinationAlreadyRecommended, err)
	}

	requests := recommendation.Requests()
	if got := requests[1].Status().Value(); got != DestinationRecommendationRequestStatusRequested {
		t.Fatalf("expected status to remain %q, got %q", DestinationRecommendationRequestStatusRequested, got)
	}
	assertDestinationIDs(t, recommendation.RecommendedDestinationIDs(), []DestinationID{NewDestinationID("dest-a")})
}

func TestPartyDestinationRecommendationRecordRecommendationResultAllowsDifferentDestinationID(t *testing.T) {
	t.Parallel()

	completedRequest := mustPartyDestinationRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		DestinationRecommendationRequestStatusSucceeded,
		[]DestinationID{NewDestinationID("dest-a-1")},
	)
	requestedRequest := mustPartyDestinationRecommendationRequest(
		t,
		"req-2",
		"user-2",
		1_700_000_060_000,
		DestinationRecommendationRequestStatusRequested,
		nil,
	)
	recommendation := mustPartyDestinationRecommendation(
		t,
		[]PartyDestinationRecommendationRequest{completedRequest, requestedRequest},
	)

	err := recommendation.RecordRecommendationResult(
		NewDestinationRecommendationRequestID("req-2"),
		[]DestinationID{NewDestinationID("dest-a-2")},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	assertDestinationIDs(t, recommendation.RecommendedDestinationIDs(), []DestinationID{NewDestinationID("dest-a-1"), NewDestinationID("dest-a-2")})
}

func TestPartyDestinationRecommendationRecordRecommendationResultRejectsDuplicatedDestinations(t *testing.T) {
	t.Parallel()

	request := mustPartyDestinationRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		DestinationRecommendationRequestStatusRequested,
		nil,
	)
	recommendation := mustPartyDestinationRecommendation(t, []PartyDestinationRecommendationRequest{request})

	err := recommendation.RecordRecommendationResult(
		NewDestinationRecommendationRequestID("req-1"),
		[]DestinationID{
			NewDestinationID("dest-a"),
			NewDestinationID("dest-a"),
		},
	)
	if !errors.Is(err, ErrDestinationAlreadyRecommended) {
		t.Fatalf("expected error %v, got %v", ErrDestinationAlreadyRecommended, err)
	}
	assertDestinationIDs(t, recommendation.RecommendedDestinationIDs(), nil)
}

func TestPartyDestinationRecommendationRecordRecommendationFailure(t *testing.T) {
	t.Parallel()

	request := mustPartyDestinationRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		DestinationRecommendationRequestStatusRequested,
		nil,
	)
	recommendation := mustPartyDestinationRecommendation(t, []PartyDestinationRecommendationRequest{request})

	err := recommendation.RecordRecommendationFailure(NewDestinationRecommendationRequestID("req-1"))
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	requests := recommendation.Requests()
	if got := requests[0].Status().Value(); got != DestinationRecommendationRequestStatusFailed {
		t.Fatalf("expected status %q, got %q", DestinationRecommendationRequestStatusFailed, got)
	}
}

func TestPartyDestinationRecommendationRejectsCompletingUnknownOrCompletedRequest(t *testing.T) {
	t.Parallel()

	request := mustPartyDestinationRecommendationRequest(
		t,
		"req-1",
		"user-1",
		1_700_000_000_000,
		DestinationRecommendationRequestStatusNoDestinationFound,
		nil,
	)
	recommendation := mustPartyDestinationRecommendation(t, []PartyDestinationRecommendationRequest{request})

	err := recommendation.RecordRecommendationResult(NewDestinationRecommendationRequestID("req-x"), nil)
	if !errors.Is(err, ErrDestinationRecommendationRequestNotFound) {
		t.Fatalf("expected error %v, got %v", ErrDestinationRecommendationRequestNotFound, err)
	}

	err = recommendation.RecordRecommendationResult(NewDestinationRecommendationRequestID("req-1"), nil)
	if !errors.Is(err, ErrDestinationRecommendationRequestAlreadyCompleted) {
		t.Fatalf("expected error %v, got %v", ErrDestinationRecommendationRequestAlreadyCompleted, err)
	}
}

func TestNewPartyDestinationRecommendationRejectsInvalidRequests(t *testing.T) {
	t.Parallel()

	t.Run("too many requests", func(t *testing.T) {
		t.Parallel()

		requests := []PartyDestinationRecommendationRequest{
			mustPartyDestinationRecommendationRequest(t, "req-1", "user-1", 1, DestinationRecommendationRequestStatusFailed, nil),
			mustPartyDestinationRecommendationRequest(t, "req-2", "user-1", 2, DestinationRecommendationRequestStatusFailed, nil),
			mustPartyDestinationRecommendationRequest(t, "req-3", "user-1", 3, DestinationRecommendationRequestStatusFailed, nil),
			mustPartyDestinationRecommendationRequest(t, "req-4", "user-1", 4, DestinationRecommendationRequestStatusFailed, nil),
			mustPartyDestinationRecommendationRequest(t, "req-5", "user-1", 5, DestinationRecommendationRequestStatusFailed, nil),
			mustPartyDestinationRecommendationRequest(t, "req-6", "user-1", 6, DestinationRecommendationRequestStatusFailed, nil),
		}
		_, err := NewPartyDestinationRecommendation(NewPartyID("party-1"), requests)
		if !errors.Is(err, ErrInvalidDestinationRecommendationRequestCount) {
			t.Fatalf("expected error %v, got %v", ErrInvalidDestinationRecommendationRequestCount, err)
		}
	})

	t.Run("duplicated request id", func(t *testing.T) {
		t.Parallel()

		requests := []PartyDestinationRecommendationRequest{
			mustPartyDestinationRecommendationRequest(t, "req-1", "user-1", 1, DestinationRecommendationRequestStatusFailed, nil),
			mustPartyDestinationRecommendationRequest(t, "req-1", "user-2", 2, DestinationRecommendationRequestStatusFailed, nil),
		}
		_, err := NewPartyDestinationRecommendation(NewPartyID("party-1"), requests)
		if !errors.Is(err, ErrDestinationRecommendationRequestAlreadyExists) {
			t.Fatalf("expected error %v, got %v", ErrDestinationRecommendationRequestAlreadyExists, err)
		}
	})

	t.Run("duplicated recommended destination", func(t *testing.T) {
		t.Parallel()

		requests := []PartyDestinationRecommendationRequest{
			mustPartyDestinationRecommendationRequest(
				t,
				"req-1",
				"user-1",
				1,
				DestinationRecommendationRequestStatusSucceeded,
				[]DestinationID{NewDestinationID("dest-a")},
			),
			mustPartyDestinationRecommendationRequest(
				t,
				"req-2",
				"user-2",
				2,
				DestinationRecommendationRequestStatusSucceeded,
				[]DestinationID{NewDestinationID("dest-a")},
			),
		}
		_, err := NewPartyDestinationRecommendation(NewPartyID("party-1"), requests)
		if !errors.Is(err, ErrDestinationAlreadyRecommended) {
			t.Fatalf("expected error %v, got %v", ErrDestinationAlreadyRecommended, err)
		}
	})
}

func mustDestinationRecommendationRequestStatus(t *testing.T, value string) DestinationRecommendationRequestStatus {
	t.Helper()

	status, err := NewDestinationRecommendationRequestStatus(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return status
}

func mustPartyDestinationRecommendationRequest(
	t *testing.T,
	id string,
	requesterID string,
	requestedAtUnixMs int64,
	statusValue string,
	destinationIDs []DestinationID,
) PartyDestinationRecommendationRequest {
	t.Helper()

	request, err := NewPartyDestinationRecommendationRequest(
		NewDestinationRecommendationRequestID(id),
		NewUserID(requesterID),
		requestedAtUnixMs,
		mustDestinationRecommendationRequestStatus(t, statusValue),
		destinationIDs,
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return request
}

func mustPartyDestinationRecommendation(
	t *testing.T,
	requests []PartyDestinationRecommendationRequest,
) PartyDestinationRecommendation {
	t.Helper()

	recommendation, err := NewPartyDestinationRecommendation(NewPartyID("party-1"), requests)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return recommendation
}

func assertDestinationIDs(t *testing.T, got []DestinationID, want []DestinationID) {
	t.Helper()

	if len(got) != len(want) {
		t.Fatalf("expected %d destination ids, got %d: %v", len(want), len(got), got)
	}
	for i := range want {
		if got[i].Value() != want[i].Value() {
			t.Fatalf("expected destination id at %d to be %q, got %q", i, want[i].Value(), got[i].Value())
		}
	}
}
