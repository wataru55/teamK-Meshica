package usecase

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
)

func TestListPartyParticipantsUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns participants for party", func(t *testing.T) {
		t.Parallel()

		expected := []interactionmodel.User{
			mustNewUsecaseUser(t, "user-1", "Alice"),
			mustNewUsecaseUser(t, "user-2", "Bob"),
		}

		useCase, err := NewListPartyParticipantsUseCase(stubUsecaseListPartyParticipantsService{
			listPartyParticipants: func(_ context.Context, input interactionservice.ListPartyParticipantsInput) ([]interactionmodel.User, error) {
				if got := input.PartyID.Value(); got != "party-1" {
					t.Fatalf("expected party id %q, got %q", "party-1", got)
				}
				return expected, nil
			},
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		got, err := useCase.Execute(context.Background(), ListPartyParticipantsInput{
			UserID:  interactionmodel.NewUserID("user-1"),
			PartyID: interactionmodel.NewPartyID("party-1"),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if len(got) != 2 {
			t.Fatalf("expected %d users, got %d", 2, len(got))
		}
	})

	t.Run("returns setup error when service is not configured", func(t *testing.T) {
		t.Parallel()

		_, err := NewListPartyParticipantsUseCase(nil)
		if !errors.Is(err, ErrListPartyParticipantsServiceNotConfigured) {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("propagates service error", func(t *testing.T) {
		t.Parallel()

		expectedErr := interactionmodel.ErrUserNotInParty
		useCase, err := NewListPartyParticipantsUseCase(stubUsecaseListPartyParticipantsService{
			listPartyParticipants: func(context.Context, interactionservice.ListPartyParticipantsInput) ([]interactionmodel.User, error) {
				return nil, expectedErr
			},
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		_, err = useCase.Execute(context.Background(), ListPartyParticipantsInput{
			UserID:  interactionmodel.NewUserID("user-1"),
			PartyID: interactionmodel.NewPartyID("party-1"),
		})
		if !errors.Is(err, expectedErr) {
			t.Fatalf("expected error %v, got %v", expectedErr, err)
		}
	})
}

type stubUsecaseListPartyParticipantsService struct {
	listPartyParticipants func(ctx context.Context, input interactionservice.ListPartyParticipantsInput) ([]interactionmodel.User, error)
}

func (s stubUsecaseListPartyParticipantsService) ListPartyParticipants(
	ctx context.Context,
	input interactionservice.ListPartyParticipantsInput,
) ([]interactionmodel.User, error) {
	if s.listPartyParticipants == nil {
		return nil, nil
	}
	return s.listPartyParticipants(ctx, input)
}

func mustNewUsecaseUser(t *testing.T, id string, name string) interactionmodel.User {
	t.Helper()

	userName, err := interactionmodel.NewUserName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return interactionmodel.NewUser(
		interactionmodel.NewUserID(id),
		userName,
		nil,
	)
}
