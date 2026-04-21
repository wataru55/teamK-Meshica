package model

import (
	"errors"
	"testing"
)

func TestNewPartyStatus(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		value     string
		wantValue string
		wantErr   error
	}{
		{
			name:      "active",
			value:     PartyStatusActive,
			wantValue: PartyStatusActive,
		},
		{
			name:      "waiting",
			value:     PartyStatusWaiting,
			wantValue: PartyStatusWaiting,
		},
		{
			name:      "archive",
			value:     PartyStatusArchive,
			wantValue: PartyStatusArchive,
		},
		{
			name:      "canceled",
			value:     PartyStatusCanceled,
			wantValue: PartyStatusCanceled,
		},
		{
			name:    "invalid",
			value:   "done",
			wantErr: ErrInvalidPartyStatus,
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := NewPartyStatus(tt.value)
			if tt.wantErr != nil {
				if !errors.Is(err, tt.wantErr) {
					t.Fatalf("expected error %v, got %v", tt.wantErr, err)
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got.Value() != tt.wantValue {
				t.Fatalf("expected %q, got %q", tt.wantValue, got.Value())
			}
		})
	}
}

func TestNewMatchMakingStatus(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		value     string
		wantValue string
		wantErr   error
	}{
		{
			name:      "none",
			value:     MatchMakingStatusNone,
			wantValue: MatchMakingStatusNone,
		},
		{
			name:      "waiting",
			value:     MatchMakingStatusWaiting,
			wantValue: MatchMakingStatusWaiting,
		},
		{
			name:      "matched",
			value:     MatchMakingStatusMatched,
			wantValue: MatchMakingStatusMatched,
		},
		{
			name:    "invalid",
			value:   "archived",
			wantErr: ErrInvalidMatchMakingStatus,
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := NewMatchMakingStatus(tt.value)
			if tt.wantErr != nil {
				if !errors.Is(err, tt.wantErr) {
					t.Fatalf("expected error %v, got %v", tt.wantErr, err)
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got.Value() != tt.wantValue {
				t.Fatalf("expected %q, got %q", tt.wantValue, got.Value())
			}
		})
	}
}

func TestPartyLifecycle(t *testing.T) {
	t.Parallel()

	waitingStatus, err := NewPartyStatus(PartyStatusWaiting)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	party := NewParty(
		NewPartyID("party-1"),
		waitingStatus,
	)

	activeStatus, err := NewPartyStatus(PartyStatusActive)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	party.ChangePartyStatus(activeStatus)
	if got := party.Status().Value(); got != PartyStatusActive {
		t.Fatalf("expected status %q, got %q", PartyStatusActive, got)
	}

	archiveStatus, err := NewPartyStatus(PartyStatusArchive)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	party.ChangePartyStatus(archiveStatus)
	if got := party.Status().Value(); got != PartyStatusArchive {
		t.Fatalf("expected status %q, got %q", PartyStatusArchive, got)
	}

	canceledStatus, err := NewPartyStatus(PartyStatusCanceled)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	party.ChangePartyStatus(canceledStatus)
	if got := party.Status().Value(); got != PartyStatusCanceled {
		t.Fatalf("expected status %q, got %q", PartyStatusCanceled, got)
	}

	if got := len(party.Users()); got != 0 {
		t.Fatalf("expected %d users, got %d", 0, got)
	}
}

func TestPartyAddUser(t *testing.T) {
	t.Parallel()

	waitingStatus, err := NewPartyStatus(PartyStatusWaiting)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	party := NewParty(
		NewPartyID("party-1"),
		waitingStatus,
	)

	userStatus, err := NewMatchMakingStatus(MatchMakingStatusNone)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if err := party.AddUser(NewUser(NewUserID("user-1"), NewOrganizationID("org-1"), userStatus, true)); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	users := party.Users()
	if got := len(users); got != 1 {
		t.Fatalf("expected %d users, got %d", 1, got)
	}
	if got := users[0].ID().Value(); got != "user-1" {
		t.Fatalf("expected user id %q, got %q", "user-1", got)
	}
}

func TestPartyAddUserReturnsErrorWhenDuplicated(t *testing.T) {
	t.Parallel()

	waitingStatus, err := NewPartyStatus(PartyStatusWaiting)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	party := NewParty(
		NewPartyID("party-1"),
		waitingStatus,
	)

	userStatus, err := NewMatchMakingStatus(MatchMakingStatusNone)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if err := party.AddUser(NewUser(NewUserID("user-1"), NewOrganizationID("org-1"), userStatus, true)); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	err = party.AddUser(NewUser(NewUserID("user-1"), NewOrganizationID("org-1"), userStatus, true))
	if !errors.Is(err, ErrUserAlreadyInParty) {
		t.Fatalf("expected error %v, got %v", ErrUserAlreadyInParty, err)
	}
}

func TestPartyAddUserReturnsErrorWhenOrganizationIsDifferent(t *testing.T) {
	t.Parallel()

	waitingStatus, err := NewPartyStatus(PartyStatusWaiting)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	party := NewParty(
		NewPartyID("party-1"),
		waitingStatus,
	)

	userStatus, err := NewMatchMakingStatus(MatchMakingStatusNone)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if err := party.AddUser(NewUser(NewUserID("user-1"), NewOrganizationID("org-1"), userStatus, true)); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	err = party.AddUser(NewUser(NewUserID("user-2"), NewOrganizationID("org-2"), userStatus, true))
	if !errors.Is(err, ErrUserFromDifferentOrganization) {
		t.Fatalf("expected error %v, got %v", ErrUserFromDifferentOrganization, err)
	}
}

func TestOrganizationID(t *testing.T) {
	t.Parallel()

	organizationID := NewOrganizationID("org-1")

	if got := organizationID.Value(); got != "org-1" {
		t.Fatalf("expected organization id %q, got %q", "org-1", got)
	}
}

func TestUserID(t *testing.T) {
	t.Parallel()

	userID := NewUserID("user-1")

	if got := userID.Value(); got != "user-1" {
		t.Fatalf("expected user id %q, got %q", "user-1", got)
	}
}

func TestUser(t *testing.T) {
	t.Parallel()

	matchMakingStatus, err := NewMatchMakingStatus(MatchMakingStatusWaiting)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	user := NewUser(NewUserID("user-1"), NewOrganizationID("org-1"), matchMakingStatus, true)

	if got := user.ID().Value(); got != "user-1" {
		t.Fatalf("expected user id %q, got %q", "user-1", got)
	}
	if got := user.OrganizationID().Value(); got != "org-1" {
		t.Fatalf("expected organization id %q, got %q", "org-1", got)
	}
	if got := user.MatchMakingStatus().Value(); got != MatchMakingStatusWaiting {
		t.Fatalf("expected matchmaking status %q, got %q", MatchMakingStatusWaiting, got)
	}
	if !user.IsActive() {
		t.Fatal("expected user to be active")
	}
}

func TestUserChangeMatchMakingStatus(t *testing.T) {
	t.Parallel()

	initialStatus, err := NewMatchMakingStatus(MatchMakingStatusNone)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	nextStatus, err := NewMatchMakingStatus(MatchMakingStatusMatched)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	user := NewUser(NewUserID("user-1"), NewOrganizationID("org-1"), initialStatus, true)
	user.ChangeMatchMakingStatus(nextStatus)

	if got := user.MatchMakingStatus().Value(); got != MatchMakingStatusMatched {
		t.Fatalf("expected updated user status %q, got %q", MatchMakingStatusMatched, got)
	}
}
