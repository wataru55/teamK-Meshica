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

func TestPartyHasUser(t *testing.T) {
	t.Parallel()

	status, err := NewPartyStatus(PartyStatusActive)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	party, err := NewParty(
		NewPartyID("party-1"),
		status,
		1700000000000,
		1700000005000,
		[]User{newTestUser(t, "user-1", "Meshica Taro", "/avatars/user-1.png")},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if !party.HasUser(NewUserID("user-1")) {
		t.Fatal("expected party to contain user-1")
	}
	if party.HasUser(NewUserID("user-2")) {
		t.Fatal("expected party not to contain user-2")
	}
}

func TestPartySendMessage(t *testing.T) {
	t.Parallel()

	status, err := NewPartyStatus(PartyStatusActive)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	party, err := NewParty(
		NewPartyID("party-1"),
		status,
		1700000000000,
		1700000005000,
		[]User{newTestUser(t, "user-1", "Meshica Taro", "/avatars/user-1.png")},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	content, err := NewMessageContent("ランチどうしますか？")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	message, err := party.SendMessage(
		NewMessageID("message-1"),
		NewUserID("user-1"),
		&content,
		1700000004000,
		1700000005000,
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got := message.PartyID().Value(); got != "party-1" {
		t.Fatalf("expected party id %q, got %q", "party-1", got)
	}
}

func TestPartySendMessageReturnsErrorWhenSenderNotInParty(t *testing.T) {
	t.Parallel()

	status, err := NewPartyStatus(PartyStatusActive)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	party, err := NewParty(
		NewPartyID("party-1"),
		status,
		1700000000000,
		1700000005000,
		[]User{newTestUser(t, "user-1", "Meshica Taro", "/avatars/user-1.png")},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	content, err := NewMessageContent("ランチどうしますか？")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	_, err = party.SendMessage(
		NewMessageID("message-1"),
		NewUserID("user-2"),
		&content,
		1700000004000,
		1700000005000,
	)
	if !errors.Is(err, ErrUserNotInParty) {
		t.Fatalf("expected error %v, got %v", ErrUserNotInParty, err)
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

func TestNewMessageWithPreviewImage(t *testing.T) {
	t.Parallel()

	imageURL := "https://example.com/image.png"
	imageDescription := "ランチ画像"
	message := NewMessageWithPreviewImage(
		NewMessageID("message-2"),
		NewPartyID("party-1"),
		NewUserID("bot-1"),
		nil,
		&imageURL,
		&imageDescription,
		1700000004000,
		1700000005000,
	)

	if message.PreviewImageURL() == nil || *message.PreviewImageURL() != imageURL {
		t.Fatalf("expected preview image url %q, got %v", imageURL, message.PreviewImageURL())
	}
	if message.PreviewImageDescription() == nil || *message.PreviewImageDescription() != imageDescription {
		t.Fatalf("expected preview image description %q, got %v", imageDescription, message.PreviewImageDescription())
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

func TestNewBot(t *testing.T) {
	t.Parallel()

	bot := NewBot(NewBotID("bot-1"), mustUserName(t, "Meshica Bot"))
	if got := bot.ID().Value(); got != "bot-1" {
		t.Fatalf("expected bot id %q, got %q", "bot-1", got)
	}
	if got := bot.Name().Value(); got != "Meshica Bot" {
		t.Fatalf("expected bot name %q, got %q", "Meshica Bot", got)
	}
}

func TestNewDestinationRecommendationOutcome(t *testing.T) {
	t.Parallel()

	got, err := NewDestinationRecommendationOutcome(DestinationRecommendationOutcomeNoDestinationFound)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got.Value() != DestinationRecommendationOutcomeNoDestinationFound {
		t.Fatalf("expected %q, got %q", DestinationRecommendationOutcomeNoDestinationFound, got.Value())
	}
}

func TestNewDestinationRecommendationOutcomeReturnsErrorWhenInvalid(t *testing.T) {
	t.Parallel()

	if _, err := NewDestinationRecommendationOutcome("processing"); !errors.Is(err, ErrInvalidDestinationRecommendationOutcome) {
		t.Fatalf("expected error %v, got %v", ErrInvalidDestinationRecommendationOutcome, err)
	}
}

func TestNewBotMessageKind(t *testing.T) {
	t.Parallel()

	got, err := NewBotMessageKind(BotMessageKindRateLimited)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got.Value() != BotMessageKindRateLimited {
		t.Fatalf("expected %q, got %q", BotMessageKindRateLimited, got.Value())
	}
}

func TestNewDestinationRecommendationRequest(t *testing.T) {
	t.Parallel()

	outcome, err := NewDestinationRecommendationOutcome(DestinationRecommendationOutcomeSucceeded)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	request := NewDestinationRecommendationRequest(
		NewDestinationRecommendationRequestID("req-1"),
		NewPartyID("party-1"),
		NewUserID("user-1"),
		1700000000000,
		outcome,
	)

	if got := request.ID().Value(); got != "req-1" {
		t.Fatalf("expected request id %q, got %q", "req-1", got)
	}
	if got := request.RequesterID().Value(); got != "user-1" {
		t.Fatalf("expected requester id %q, got %q", "user-1", got)
	}
	if got := request.Outcome().Value(); got != DestinationRecommendationOutcomeSucceeded {
		t.Fatalf("expected outcome %q, got %q", DestinationRecommendationOutcomeSucceeded, got)
	}
}

func TestNewBotMessagePlanCopiesDestinations(t *testing.T) {
	t.Parallel()

	kind, err := NewBotMessageKind(BotMessageKindSucceededSummary)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	destinations := []Destination{
		NewDestination(NewDestinationID("dest-a"), "A", 35.0, 139.0, "https://example.com/a", testStringPtr("https://example.com/a.png")),
	}
	plan := NewBotMessagePlan(kind, destinations)
	destinations[0] = NewDestination(NewDestinationID("dest-b"), "B", 35.0, 139.0, "https://example.com/b", testStringPtr("https://example.com/b.png"))

	got := plan.Destinations()
	if len(got) != 1 {
		t.Fatalf("expected 1 destination, got %d", len(got))
	}
	if got[0].Name() != "A" {
		t.Fatalf("expected destination name %q, got %q", "A", got[0].Name())
	}
}

func testStringPtr(value string) *string {
	return &value
}

func TestRecommendationRateLimitPolicyAllows(t *testing.T) {
	t.Parallel()

	policy := NewRecommendationRateLimitPolicy(60_000)
	if policy.Allows(1_700_000_000_000, 1_700_000_059_999) {
		t.Fatal("expected rate limit to deny request inside interval")
	}
	if !policy.Allows(1_700_000_000_000, 1_700_000_060_000) {
		t.Fatal("expected rate limit to allow request at interval boundary")
	}
}

func newTestUser(t *testing.T, id string, name string, avatarPath string) User {
	t.Helper()

	userName := mustUserName(t, name)
	path, err := NewAvatarPath(avatarPath)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return NewUser(NewUserID(id), userName, &path)
}

func mustUserName(t *testing.T, name string) UserName {
	t.Helper()

	userName, err := NewUserName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return userName
}
