package service

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

func TestSendMessageServiceCreateMessage(t *testing.T) {
	t.Parallel()

	t.Run("creates message when sender belongs to party", func(t *testing.T) {
		t.Parallel()

		service, err := NewSendMessageService(stubSendMessagePartyRepository{hasUser: true})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		message, err := service.CreateMessage(context.Background(), newServiceTestInput(t, "party-1", "user-1", "hello"))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if message == nil {
			t.Fatal("expected message to be created")
		}
		if got := message.PartyID().Value(); got != "party-1" {
			t.Fatalf("expected party id %q, got %q", "party-1", got)
		}
	})

	t.Run("returns error when sender does not belong to party", func(t *testing.T) {
		t.Parallel()

		service, err := NewSendMessageService(stubSendMessagePartyRepository{hasUser: false})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		_, err = service.CreateMessage(context.Background(), newServiceTestInput(t, "party-1", "user-1", "hello"))
		if !errors.Is(err, interactionmodel.ErrUserNotInParty) {
			t.Fatalf("expected error %v, got %v", interactionmodel.ErrUserNotInParty, err)
		}
	})

	t.Run("returns setup error when party repository is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewSendMessageService(nil)
		if !errors.Is(err, ErrPartyRepositoryNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrPartyRepositoryNotConfigured, err)
		}
	})
}

type stubSendMessagePartyRepository struct {
	hasUser bool
	err     error
}

func (r stubSendMessagePartyRepository) FindByID(ctx context.Context, id interactionmodel.PartyID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (r stubSendMessagePartyRepository) FindActiveByUserID(ctx context.Context, userID interactionmodel.UserID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (r stubSendMessagePartyRepository) HasUser(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	userID interactionmodel.UserID,
) (bool, error) {
	return r.hasUser, r.err
}

func (r stubSendMessagePartyRepository) Create(ctx context.Context, party *interactionmodel.Party) error {
	return nil
}

func (r stubSendMessagePartyRepository) Update(ctx context.Context, party *interactionmodel.Party) error {
	return nil
}

func newServiceTestInput(t *testing.T, partyID string, senderID string, content string) CreateMessageInput {
	t.Helper()

	messageContent, err := interactionmodel.NewMessageContent(content)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return CreateMessageInput{
		PartyID:         interactionmodel.NewPartyID(partyID),
		SenderID:        interactionmodel.NewUserID(senderID),
		Content:         &messageContent,
		MessageID:       interactionmodel.NewMessageID("message-1"),
		CreatedAtUnixMs: 1700000004000,
		UpdatedAtUnixMs: 1700000005000,
	}
}
