package model

import (
	"errors"
	"testing"
)

func TestNewBuddy(t *testing.T) {
	t.Parallel()

	buddy, err := NewBuddy(
		NewBuddyID("buddy-1"),
		[]UserID{
			NewUserID("user-2"),
			NewUserID("user-1"),
		},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if got := buddy.ID().Value(); got != "buddy-1" {
		t.Fatalf("expected buddy id %q, got %q", "buddy-1", got)
	}

	userIDs := buddy.UserIDs()
	if got := len(userIDs); got != 2 {
		t.Fatalf("expected %d users, got %d", 2, got)
	}
	if got := userIDs[0].Value(); got != "user-1" {
		t.Fatalf("expected first user id %q, got %q", "user-1", got)
	}
	if got := userIDs[1].Value(); got != "user-2" {
		t.Fatalf("expected second user id %q, got %q", "user-2", got)
	}
}

func TestNewBuddyReturnsErrorWhenMemberCountIsNotTwo(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name    string
		userIDs []UserID
	}{
		{
			name: "zero users",
		},
		{
			name: "one user",
			userIDs: []UserID{
				NewUserID("user-1"),
			},
		},
		{
			name: "three users",
			userIDs: []UserID{
				NewUserID("user-1"),
				NewUserID("user-2"),
				NewUserID("user-3"),
			},
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			if _, err := NewBuddy(NewBuddyID("buddy-1"), tt.userIDs); !errors.Is(err, ErrInvalidBuddyMemberCount) {
				t.Fatalf("expected error %v, got %v", ErrInvalidBuddyMemberCount, err)
			}
		})
	}
}

func TestNewBuddyReturnsErrorWhenUsersAreDuplicated(t *testing.T) {
	t.Parallel()

	_, err := NewBuddy(
		NewBuddyID("buddy-1"),
		[]UserID{
			NewUserID("user-1"),
			NewUserID("user-1"),
		},
	)
	if !errors.Is(err, ErrDuplicatedBuddyMember) {
		t.Fatalf("expected error %v, got %v", ErrDuplicatedBuddyMember, err)
	}
}

func TestBuddyHasUser(t *testing.T) {
	t.Parallel()

	buddy, err := NewBuddy(
		NewBuddyID("buddy-1"),
		[]UserID{
			NewUserID("user-1"),
			NewUserID("user-2"),
		},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if !buddy.HasUser(NewUserID("user-1")) {
		t.Fatal("expected user-1 to belong to buddy")
	}
	if buddy.HasUser(NewUserID("user-3")) {
		t.Fatal("expected user-3 not to belong to buddy")
	}
}

func TestBuddyBuddyUserIDOf(t *testing.T) {
	t.Parallel()

	buddy, err := NewBuddy(
		NewBuddyID("buddy-1"),
		[]UserID{
			NewUserID("user-1"),
			NewUserID("user-2"),
		},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	buddyUserID, err := buddy.BuddyUserIDOf(NewUserID("user-1"))
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got := buddyUserID.Value(); got != "user-2" {
		t.Fatalf("expected buddy user id %q, got %q", "user-2", got)
	}
}

func TestBuddyBuddyUserIDOfReturnsErrorWhenUserIsNotInBuddy(t *testing.T) {
	t.Parallel()

	buddy, err := NewBuddy(
		NewBuddyID("buddy-1"),
		[]UserID{
			NewUserID("user-1"),
			NewUserID("user-2"),
		},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	_, err = buddy.BuddyUserIDOf(NewUserID("user-3"))
	if !errors.Is(err, ErrUserNotInBuddy) {
		t.Fatalf("expected error %v, got %v", ErrUserNotInBuddy, err)
	}
}
