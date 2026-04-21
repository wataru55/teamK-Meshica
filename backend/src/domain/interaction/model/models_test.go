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
		{name: "active", value: PartyStatusActive, wantValue: PartyStatusActive},
		{name: "waiting", value: PartyStatusWaiting, wantValue: PartyStatusWaiting},
		{name: "archive", value: PartyStatusArchive, wantValue: PartyStatusArchive},
		{name: "canceled", value: PartyStatusCanceled, wantValue: PartyStatusCanceled},
		{name: "invalid", value: "done", wantErr: ErrInvalidPartyStatus},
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

func TestNewParty(t *testing.T) {
	t.Parallel()

	status, err := NewPartyStatus(PartyStatusActive)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	member := newTestUser(t, "user-1", "Meshica Taro", "/avatars/user-1.png")
	party, err := NewParty(NewPartyID("party-1"), status, 1700000000000, 1700000005000, []User{member})
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got := party.CreatedAtUnixMs(); got != 1700000000000 {
		t.Fatalf("expected created at %d, got %d", 1700000000000, got)
	}
	if got := party.UpdatedAtUnixMs(); got != 1700000005000 {
		t.Fatalf("expected updated at %d, got %d", 1700000005000, got)
	}

	users := party.Users()
	if got := len(users); got != 1 {
		t.Fatalf("expected %d users, got %d", 1, got)
	}
	if got := users[0].ID().Value(); got != "user-1" {
		t.Fatalf("expected user id %q, got %q", "user-1", got)
	}
	if got := users[0].Name().Value(); got != "Meshica Taro" {
		t.Fatalf("expected user name %q, got %q", "Meshica Taro", got)
	}
	if users[0].AvatarPath() == nil {
		t.Fatal("expected avatar path to be present")
	}
	if got := users[0].AvatarPath().Value(); got != "/avatars/user-1.png" {
		t.Fatalf("expected avatar path %q, got %q", "/avatars/user-1.png", got)
	}
}

func TestNewPartyReturnsErrorWhenDuplicatedUsers(t *testing.T) {
	t.Parallel()

	status, err := NewPartyStatus(PartyStatusActive)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	member := newTestUser(t, "user-1", "Meshica Taro", "/avatars/user-1.png")
	if _, err := NewParty(NewPartyID("party-1"), status, 1700000000000, 1700000005000, []User{member, member}); !errors.Is(err, ErrUserAlreadyInParty) {
		t.Fatalf("expected error %v, got %v", ErrUserAlreadyInParty, err)
	}
}

func TestNewMessage(t *testing.T) {
	t.Parallel()

	content, err := NewMessageContent("ランチどうしますか？")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	message := NewMessage(
		NewMessageID("message-1"),
		NewPartyID("party-1"),
		NewUserID("user-1"),
		&content,
		1700000004000,
		1700000005000,
	)

	if got := message.ID().Value(); got != "message-1" {
		t.Fatalf("expected message id %q, got %q", "message-1", got)
	}
	if message.Content() == nil {
		t.Fatal("expected content to be present")
	}
	if got := message.Content().Value(); got != content.Value() {
		t.Fatalf("expected content %q, got %q", content.Value(), got)
	}
	if got := message.CreatedAtUnixMs(); got != 1700000004000 {
		t.Fatalf("expected created at %d, got %d", 1700000004000, got)
	}
	if got := message.UpdatedAtUnixMs(); got != 1700000005000 {
		t.Fatalf("expected updated at %d, got %d", 1700000005000, got)
	}
}

func TestNewMessageAllowsNilContent(t *testing.T) {
	t.Parallel()

	message := NewMessage(
		NewMessageID("message-2"),
		NewPartyID("party-1"),
		NewUserID("user-1"),
		nil,
		1700000004000,
		1700000005000,
	)
	if message.Content() != nil {
		t.Fatal("expected content to be nil")
	}
}

func TestNewMessageContent(t *testing.T) {
	t.Parallel()

	content, err := NewMessageContent("こんにちは")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if got := content.Value(); got != "こんにちは" {
		t.Fatalf("expected content %q, got %q", "こんにちは", got)
	}
}

func TestNewMessageContentReturnsErrorWhenEmpty(t *testing.T) {
	t.Parallel()

	_, err := NewMessageContent("")
	if !errors.Is(err, ErrInvalidMessageContent) {
		t.Fatalf("expected error %v, got %v", ErrInvalidMessageContent, err)
	}
}

func TestNewUser(t *testing.T) {
	t.Parallel()

	user := newTestUser(t, "user-1", "Meshica Taro", "/avatars/user-1.png")

	if got := user.ID().Value(); got != "user-1" {
		t.Fatalf("expected user id %q, got %q", "user-1", got)
	}
	if got := user.Name().Value(); got != "Meshica Taro" {
		t.Fatalf("expected user name %q, got %q", "Meshica Taro", got)
	}
	if user.AvatarPath() == nil {
		t.Fatal("expected avatar path to be present")
	}
	if got := user.AvatarPath().Value(); got != "/avatars/user-1.png" {
		t.Fatalf("expected avatar path %q, got %q", "/avatars/user-1.png", got)
	}
}

func newTestUser(t *testing.T, id string, name string, avatarPath string) User {
	t.Helper()

	userName, err := NewUserName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	path, err := NewAvatarPath(avatarPath)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return NewUser(NewUserID(id), userName, &path)
}
