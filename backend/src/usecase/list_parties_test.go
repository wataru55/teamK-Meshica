package usecase

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

func TestListPartiesUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns party summaries for user", func(t *testing.T) {
		t.Parallel()

		status, err := interactionmodel.NewPartyStatus(interactionmodel.PartyStatusActive)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		party, err := interactionmodel.NewParty(
			interactionmodel.NewPartyID("party-1"),
			status,
			1700000000000,
			1700000005000,
			nil,
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		messageContent := mustNewMessageContentPtr(t, "hello")
		expected := []interactionrepository.ListPartiesSummary{
			{
				Party: party,
				LastMessage: interactionmodel.NewMessage(
					interactionmodel.NewMessageID("message-1"),
					interactionmodel.NewPartyID("party-1"),
					interactionmodel.NewUserID("user-2"),
					messageContent,
					1700000004000,
					1700000005000,
				),
			},
		}

		useCase := NewListPartiesUseCase(stubListPartiesQueryRepository{
			listPartiesByUserID: func(_ context.Context, userID interactionmodel.UserID) ([]interactionrepository.ListPartiesSummary, error) {
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user id %q, got %q", "user-1", got)
				}
				return expected, nil
			},
		})

		got, err := useCase.Execute(context.Background(), ListPartiesInput{
			UserID: interactionmodel.NewUserID("user-1"),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if len(got) != 1 {
			t.Fatalf("expected %d parties, got %d", 1, len(got))
		}
		if got[0].Party == nil {
			t.Fatal("expected party to be present")
		}
		if got[0].Party.ID().Value() != "party-1" {
			t.Fatalf("expected party id %q, got %q", "party-1", got[0].Party.ID().Value())
		}
		if got[0].Party.CreatedAtUnixMs() != 1700000000000 {
			t.Fatalf("expected party created at %d, got %d", 1700000000000, got[0].Party.CreatedAtUnixMs())
		}
		if got[0].LastMessage == nil {
			t.Fatal("expected last message to be present")
		}
		if got[0].LastMessage.ID().Value() != "message-1" {
			t.Fatalf("expected message id %q, got %q", "message-1", got[0].LastMessage.ID().Value())
		}
		if got[0].LastMessage.Content() == nil || got[0].LastMessage.Content().Value() != "hello" {
			t.Fatal("expected last message content to be present")
		}
		if got[0].LastMessage.CreatedAtUnixMs() != 1700000004000 {
			t.Fatalf("expected message created at %d, got %d", 1700000004000, got[0].LastMessage.CreatedAtUnixMs())
		}
	})

	t.Run("returns error when repository is not configured", func(t *testing.T) {
		t.Parallel()

		useCase := NewListPartiesUseCase(nil)

		_, err := useCase.Execute(context.Background(), ListPartiesInput{
			UserID: interactionmodel.NewUserID("user-1"),
		})
		if !errors.Is(err, ErrListPartiesQueryRepositoryNotConfigured) {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("propagates repository error", func(t *testing.T) {
		t.Parallel()

		expectedErr := errors.New("query failed")
		useCase := NewListPartiesUseCase(stubListPartiesQueryRepository{
			listPartiesByUserID: func(context.Context, interactionmodel.UserID) ([]interactionrepository.ListPartiesSummary, error) {
				return nil, expectedErr
			},
		})

		_, err := useCase.Execute(context.Background(), ListPartiesInput{
			UserID: interactionmodel.NewUserID("user-1"),
		})
		if !errors.Is(err, expectedErr) {
			t.Fatalf("expected error %v, got %v", expectedErr, err)
		}
	})
}

func mustNewMessageContentPtr(t *testing.T, value string) *interactionmodel.MessageContent {
	t.Helper()

	content, err := interactionmodel.NewMessageContent(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return &content
}

type stubListPartiesQueryRepository struct {
	listPartiesByUserID func(ctx context.Context, userID interactionmodel.UserID) ([]interactionrepository.ListPartiesSummary, error)
}

func (s stubListPartiesQueryRepository) ListPartiesByUserID(
	ctx context.Context,
	userID interactionmodel.UserID,
) ([]interactionrepository.ListPartiesSummary, error) {
	if s.listPartiesByUserID == nil {
		return nil, nil
	}
	return s.listPartiesByUserID(ctx, userID)
}
