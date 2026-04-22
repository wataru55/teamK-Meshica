package usecase

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
)

func TestListPartyMessagesUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("passes latest request to service when before message id is nil", func(t *testing.T) {
		t.Parallel()

		expected := []*interactionmodel.Message{
			interactionmodel.NewMessage(
				interactionmodel.NewMessageID("message-1"),
				interactionmodel.NewPartyID("party-1"),
				interactionmodel.NewUserID("user-1"),
				mustNewMessageContentPtr(t, "hello"),
				1700000001000,
				1700000001000,
			),
		}

		useCase, err := NewListPartyMessagesUseCase(stubUsecaseListPartyMessagesService{
			listPartyMessages: func(_ context.Context, input interactionservice.ListPartyMessagesInput) ([]*interactionmodel.Message, error) {
				if got := input.PartyID.Value(); got != "party-1" {
					t.Fatalf("expected party id %q, got %q", "party-1", got)
				}
				if input.Limit != 20 {
					t.Fatalf("expected limit %d, got %d", 20, input.Limit)
				}
				if input.BeforeMessageID != nil {
					t.Fatal("expected before message id to be nil")
				}
				return expected, nil
			},
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		got, err := useCase.Execute(context.Background(), ListPartyMessagesInput{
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

	t.Run("passes before message id to service when it is set", func(t *testing.T) {
		t.Parallel()

		beforeMessageID := interactionmodel.NewMessageID("message-9")
		useCase, err := NewListPartyMessagesUseCase(stubUsecaseListPartyMessagesService{
			listPartyMessages: func(_ context.Context, input interactionservice.ListPartyMessagesInput) ([]*interactionmodel.Message, error) {
				if input.BeforeMessageID == nil || input.BeforeMessageID.Value() != "message-9" {
					t.Fatalf("expected before message id %q", "message-9")
				}
				return nil, nil
			},
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		_, err = useCase.Execute(context.Background(), ListPartyMessagesInput{
			UserID:          interactionmodel.NewUserID("user-1"),
			PartyID:         interactionmodel.NewPartyID("party-1"),
			BeforeMessageID: &beforeMessageID,
			Limit:           20,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("returns setup error when service is not configured", func(t *testing.T) {
		t.Parallel()

		_, err := NewListPartyMessagesUseCase(nil)
		if !errors.Is(err, ErrListPartyMessagesServiceNotConfigured) {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("propagates service error", func(t *testing.T) {
		t.Parallel()

		expectedErr := interactionmodel.ErrUserNotInParty
		useCase, err := NewListPartyMessagesUseCase(stubUsecaseListPartyMessagesService{
			listPartyMessages: func(context.Context, interactionservice.ListPartyMessagesInput) ([]*interactionmodel.Message, error) {
				return nil, expectedErr
			},
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		_, err = useCase.Execute(context.Background(), ListPartyMessagesInput{
			UserID:  interactionmodel.NewUserID("user-1"),
			PartyID: interactionmodel.NewPartyID("party-1"),
			Limit:   20,
		})
		if !errors.Is(err, expectedErr) {
			t.Fatalf("expected error %v, got %v", expectedErr, err)
		}
	})
}

type stubUsecaseListPartyMessagesService struct {
	listPartyMessages func(ctx context.Context, input interactionservice.ListPartyMessagesInput) ([]*interactionmodel.Message, error)
}

func (s stubUsecaseListPartyMessagesService) ListPartyMessages(
	ctx context.Context,
	input interactionservice.ListPartyMessagesInput,
) ([]*interactionmodel.Message, error) {
	if s.listPartyMessages == nil {
		return nil, nil
	}
	return s.listPartyMessages(ctx, input)
}
