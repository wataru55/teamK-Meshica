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

func TestNewOrganizationWaitingCandidates(t *testing.T) {
	t.Parallel()

	buddyA := "buddy-a"
	buddyB := "buddy-b"
	crossOrgBuddy := "cross-org-buddy"
	batches := NewOrganizationWaitingCandidates([]OrganizationWaitingUserCandidate{
		NewOrganizationWaitingSingleUserCandidate("org-a", "user-a-1"),
		NewOrganizationWaitingSingleUserCandidate("org-b", "user-b-1"),
		NewOrganizationWaitingBuddyUserCandidate("org-a", "user-a-2", buddyA),
		NewOrganizationWaitingBuddyUserCandidate("org-a", "user-a-3", buddyA),
		NewOrganizationWaitingBuddyUserCandidate("org-b", "user-b-2", buddyB),
		NewOrganizationWaitingBuddyUserCandidate("org-b", "user-b-3", buddyB),
		NewOrganizationWaitingBuddyUserCandidate("org-a", "user-cross-a", crossOrgBuddy),
		NewOrganizationWaitingBuddyUserCandidate("org-b", "user-cross-b", crossOrgBuddy),
	})

	if got, want := len(batches), 2; got != want {
		t.Fatalf("expected %d organization batches, got %d", want, got)
	}
	if got, want := batches[0].OrganizationID, "org-a"; got != want {
		t.Fatalf("expected first organization %s, got %s", want, got)
	}
	if got, want := batches[1].OrganizationID, "org-b"; got != want {
		t.Fatalf("expected second organization %s, got %s", want, got)
	}

	assertStringSlice(t, batches[0].Candidates.UserIDs, []string{"user-a-1"})
	assertBuddyGroup(t, batches[0].Candidates.BuddyGroups[0], buddyA, []string{"user-a-2", "user-a-3"})
	assertStringSlice(t, batches[1].Candidates.UserIDs, []string{"user-b-1"})
	assertBuddyGroup(t, batches[1].Candidates.BuddyGroups[0], buddyB, []string{"user-b-2", "user-b-3"})

	for _, batch := range batches {
		for _, group := range batch.Candidates.BuddyGroups {
			if group.BuddyID == crossOrgBuddy {
				t.Fatalf("expected cross organization buddy group to be skipped, got %#v", group)
			}
		}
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

func assertStringSlice(t *testing.T, got []string, want []string) {
	t.Helper()

	if len(got) != len(want) {
		t.Fatalf("expected strings %#v, got %#v", want, got)
	}
	for i, value := range want {
		if got[i] != value {
			t.Fatalf("expected strings %#v, got %#v", want, got)
		}
	}
}
