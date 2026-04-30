package service

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

func TestListPartyMessagesService(t *testing.T) {
	t.Parallel()

	t.Run("returns latest messages when before message id is nil", func(t *testing.T) {
		t.Parallel()

		expected := []*interactionmodel.Message{
			interactionmodel.NewMessage(
				interactionmodel.NewMessageID("message-1"),
				interactionmodel.NewPartyID("party-1"),
				interactionmodel.NewUserID("user-1"),
				mustServiceMessageContentPtr(t, "hello"),
				1700000001000,
				1700000001000,
			),
		}

		service, err := NewListPartyMessagesService(
			stubListPartyMessagesPartyRepository{
				party: mustServicePartyWithUsers(t, "party-1", "user-1"),
			},
			stubListPartyMessagesQueryRepository{
				listLatestPartyMessages: func(_ context.Context, partyID interactionmodel.PartyID, limit int32) ([]*interactionmodel.Message, error) {
					if got := partyID.Value(); got != "party-1" {
						t.Fatalf("expected party id %q, got %q", "party-1", got)
					}
					if limit != 20 {
						t.Fatalf("expected limit %d, got %d", 20, limit)
					}
					return expected, nil
				},
			},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		got, err := service.ListPartyMessages(context.Background(), ListPartyMessagesInput{
			UserID:  interactionmodel.NewUserID("user-1"),
			PartyID: interactionmodel.NewPartyID("party-1"),
			Limit:   20,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if len(got) != 1 {
			t.Fatalf("expected %d messages, got %d", 1, len(got))
		}
	})

	t.Run("returns previous messages when before message id is set", func(t *testing.T) {
		t.Parallel()

		beforeMessageID := interactionmodel.NewMessageID("message-9")
		expected := []*interactionmodel.Message{
			interactionmodel.NewMessage(
				interactionmodel.NewMessageID("message-2"),
				interactionmodel.NewPartyID("party-1"),
				interactionmodel.NewUserID("user-1"),
				mustServiceMessageContentPtr(t, "older"),
				1700000000000,
				1700000000000,
			),
		}

		service, err := NewListPartyMessagesService(
			stubListPartyMessagesPartyRepository{
				party: mustServicePartyWithUsers(t, "party-1", "user-1"),
			},
			stubListPartyMessagesQueryRepository{
				listPartyMessagesBefore: func(
					_ context.Context,
					partyID interactionmodel.PartyID,
					gotBeforeMessageID interactionmodel.MessageID,
					limit int32,
				) ([]*interactionmodel.Message, error) {
					if got := partyID.Value(); got != "party-1" {
						t.Fatalf("expected party id %q, got %q", "party-1", got)
					}
					if got := gotBeforeMessageID.Value(); got != "message-9" {
						t.Fatalf("expected before message id %q, got %q", "message-9", got)
					}
					if limit != 20 {
						t.Fatalf("expected limit %d, got %d", 20, limit)
					}
					return expected, nil
				},
			},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		got, err := service.ListPartyMessages(context.Background(), ListPartyMessagesInput{
			UserID:          interactionmodel.NewUserID("user-1"),
			PartyID:         interactionmodel.NewPartyID("party-1"),
			BeforeMessageID: &beforeMessageID,
			Limit:           20,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if len(got) != 1 {
			t.Fatalf("expected %d messages, got %d", 1, len(got))
		}
	})

	t.Run("returns setup error when party repository is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewListPartyMessagesService(nil, nil)
		if !errors.Is(err, ErrListPartyMessagesPartyRepositoryNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrListPartyMessagesPartyRepositoryNotConfigured, err)
		}
	})

	t.Run("returns setup error when query repository is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewListPartyMessagesService(stubListPartyMessagesPartyRepository{
			party: mustServicePartyWithUsers(t, "party-1", "user-1"),
		}, nil)
		if !errors.Is(err, ErrListPartyMessagesQueryRepositoryNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrListPartyMessagesQueryRepositoryNotConfigured, err)
		}
	})

	t.Run("returns error when user is not in party", func(t *testing.T) {
		t.Parallel()

		service, err := NewListPartyMessagesService(
			stubListPartyMessagesPartyRepository{
				party: mustServicePartyWithUsers(t, "party-1", "user-2"),
			},
			stubListPartyMessagesQueryRepository{},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		_, err = service.ListPartyMessages(context.Background(), ListPartyMessagesInput{
			UserID:  interactionmodel.NewUserID("user-1"),
			PartyID: interactionmodel.NewPartyID("party-1"),
			Limit:   20,
		})
		if !errors.Is(err, interactionmodel.ErrUserNotInParty) {
			t.Fatalf("expected error %v, got %v", interactionmodel.ErrUserNotInParty, err)
		}
	})
}
