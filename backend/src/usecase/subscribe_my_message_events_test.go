package usecase

import (
	"context"
	"errors"
	"sync"
	"testing"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

func TestSubscribeMyMessageEventsUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("emits event when last message changes", func(t *testing.T) {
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

		content1 := mustNewMessageContentPtr(t, "first")
		content2 := mustNewMessageContentPtr(t, "second")
		summaries := [][]interactionrepository.ListPartiesSummary{
			{
				{
					Party: party,
					LastMessage: interactionmodel.NewMessage(
						interactionmodel.NewMessageID("message-1"),
						interactionmodel.NewPartyID("party-1"),
						interactionmodel.NewUserID("user-1"),
						content1,
						1700000001000,
						1700000001000,
					),
				},
			},
			{
				{
					Party: party,
					LastMessage: interactionmodel.NewMessage(
						interactionmodel.NewMessageID("message-2"),
						interactionmodel.NewPartyID("party-1"),
						interactionmodel.NewUserID("user-1"),
						content2,
						1700000002000,
						1700000002000,
					),
				},
			},
		}

		var mu sync.Mutex
		callCount := 0
		listPartiesUseCase := stubSubscribeMyMessageEventsListPartiesUseCase{
			execute: func(context.Context, ListPartiesInput) ([]interactionrepository.ListPartiesSummary, error) {
				mu.Lock()
				defer mu.Unlock()
				if callCount >= len(summaries) {
					return summaries[len(summaries)-1], nil
				}
				result := summaries[callCount]
				callCount++
				return result, nil
			},
		}

		useCase, err := NewSubscribeMyMessageEventsUseCase(listPartiesUseCase, 5*time.Millisecond)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		ctx, cancel := context.WithCancel(context.Background())
		defer cancel()

		var received *interactionmodel.Message
		err = useCase.Execute(ctx, interactionmodel.NewUserID("user-1"), func(message *interactionmodel.Message) error {
			received = message
			cancel()
			return nil
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if received == nil {
			t.Fatal("expected message event to be received")
		}
		if got := received.ID().Value(); got != "message-2" {
			t.Fatalf("expected message id %q, got %q", "message-2", got)
		}
	})

	t.Run("returns setup error when list parties usecase is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewSubscribeMyMessageEventsUseCase(nil, time.Second)
		if !errors.Is(err, ErrSubscribeMyMessageEventsListPartiesUseCaseNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrSubscribeMyMessageEventsListPartiesUseCaseNotConfigured, err)
		}
	})

	t.Run("returns setup error when poll interval is invalid", func(t *testing.T) {
		t.Parallel()

		_, err := NewSubscribeMyMessageEventsUseCase(stubSubscribeMyMessageEventsListPartiesUseCase{}, 0)
		if !errors.Is(err, ErrSubscribeMyMessageEventsPollIntervalInvalid) {
			t.Fatalf("expected error %v, got %v", ErrSubscribeMyMessageEventsPollIntervalInvalid, err)
		}
	})
}

type stubSubscribeMyMessageEventsListPartiesUseCase struct {
	execute func(ctx context.Context, input ListPartiesInput) ([]interactionrepository.ListPartiesSummary, error)
}

func (s stubSubscribeMyMessageEventsListPartiesUseCase) Execute(
	ctx context.Context,
	input ListPartiesInput,
) ([]interactionrepository.ListPartiesSummary, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, input)
}
