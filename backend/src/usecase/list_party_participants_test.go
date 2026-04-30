package usecase

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

func TestListPartyParticipantsUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns participants for party", func(t *testing.T) {
		t.Parallel()

		expected := []interactionmodel.User{
			mustNewUsecaseUser(t, "user-1", "Alice"),
			mustNewUsecaseUser(t, "user-2", "Bob"),
		}

		useCase, err := NewListPartyParticipantsUseCase(stubUsecaseListPartyParticipantsPartyRepository{
			party: mustUsecasePartyWithUsers(t, "party-1", "user-1", "user-2"),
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
		if len(got) != len(expected) {
			t.Fatalf("expected %d users, got %d", len(expected), len(got))
		}
		for i := range expected {
			if got[i].ID().Value() != expected[i].ID().Value() {
				t.Fatalf("expected user id %q, got %q", expected[i].ID().Value(), got[i].ID().Value())
			}
		}
	})

	t.Run("returns setup error when party repository is not configured", func(t *testing.T) {
		t.Parallel()

		_, err := NewListPartyParticipantsUseCase(nil)
		if !errors.Is(err, ErrListPartyParticipantsPartyRepositoryNotConfigured) {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("propagates authorization error", func(t *testing.T) {
		t.Parallel()

		expectedErr := interactionmodel.ErrUserNotInParty
		useCase, err := NewListPartyParticipantsUseCase(stubUsecaseListPartyParticipantsPartyRepository{
			party: mustUsecasePartyWithUsers(t, "party-1", "user-2"),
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

	t.Run("propagates repository error", func(t *testing.T) {
		t.Parallel()

		expectedErr := errors.New("find party failed")
		useCase, err := NewListPartyParticipantsUseCase(stubUsecaseListPartyParticipantsPartyRepository{
			err: expectedErr,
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

type stubUsecaseListPartyParticipantsPartyRepository struct {
	party *interactionmodel.Party
	err   error
}

func (s stubUsecaseListPartyParticipantsPartyRepository) FindByID(context.Context, interactionmodel.PartyID) (*interactionmodel.Party, error) {
	return s.party, s.err
}

func (s stubUsecaseListPartyParticipantsPartyRepository) FindActiveByUserID(context.Context, interactionmodel.UserID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (s stubUsecaseListPartyParticipantsPartyRepository) Create(context.Context, *interactionmodel.Party) error {
	return nil
}

func (s stubUsecaseListPartyParticipantsPartyRepository) Update(context.Context, *interactionmodel.Party) error {
	return nil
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
