package model

import "testing"

func TestNewWaitingCandidates(t *testing.T) {
	t.Parallel()

	buddyA := "buddy-a"
	buddyB := "buddy-b"
	candidates := NewWaitingCandidates([]WaitingUserCandidate{
		NewWaitingSingleUserCandidate("user-1"),
		NewWaitingBuddyUserCandidate("user-2", buddyA),
		NewWaitingBuddyUserCandidate("user-3", buddyA),
		NewWaitingSingleUserCandidate("user-4"),
		NewWaitingBuddyUserCandidate("user-5", buddyB),
		NewWaitingBuddyUserCandidate("user-6", buddyB),
	})

	if got, want := len(candidates.UserIDs), 2; got != want {
		t.Fatalf("expected %d single users, got %d", want, got)
	}
	if candidates.UserIDs[0] != "user-1" || candidates.UserIDs[1] != "user-4" {
		t.Fatalf("unexpected single users: %#v", candidates.UserIDs)
	}
	if got, want := len(candidates.BuddyGroups), 2; got != want {
		t.Fatalf("expected %d buddy groups, got %d", want, got)
	}

	assertBuddyGroup(t, candidates.BuddyGroups[0], buddyA, []string{"user-2", "user-3"})
	assertBuddyGroup(t, candidates.BuddyGroups[1], buddyB, []string{"user-5", "user-6"})
	if got, want := candidates.ParticipantCount(), 6; got != want {
		t.Fatalf("expected participant count %d, got %d", want, got)
	}
}

func assertBuddyGroup(t *testing.T, got BuddyGroup, wantBuddyID string, wantUserIDs []string) {
	t.Helper()

	if got.BuddyID != wantBuddyID {
		t.Fatalf("expected buddy id %s, got %s", wantBuddyID, got.BuddyID)
	}
	if len(got.UserIDs) != len(wantUserIDs) {
		t.Fatalf("expected user ids %#v, got %#v", wantUserIDs, got.UserIDs)
	}
	for i, want := range wantUserIDs {
		if got.UserIDs[i] != want {
			t.Fatalf("expected user ids %#v, got %#v", wantUserIDs, got.UserIDs)
		}
	}
}
