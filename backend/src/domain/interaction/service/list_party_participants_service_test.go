package service

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

func TestListPartyParticipantsService(t *testing.T) {
	t.Parallel()

	t.Run("returns participants when user belongs to party", func(t *testing.T) {
		t.Parallel()

		expected := []interactionmodel.User{
			mustNewUser(t, "user-1", "Alice", "avatar/a.png"),
			mustNewUser(t, "user-2", "Bob", ""),
		}

		service, err := NewListPartyParticipantsService(
			stubListPartyParticipantsPartyRepository{hasUser: true},
			stubListPartyParticipantsQueryRepository{
				listPartyParticipants: func(_ context.Context, partyID interactionmodel.PartyID) ([]interactionmodel.User, error) {
					if got := partyID.Value(); got != "party-1" {
						t.Fatalf("expected party id %q, got %q", "party-1", got)
					}
					return expected, nil
				},
			},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		got, err := service.ListPartyParticipants(context.Background(), ListPartyParticipantsInput{
			UserID:  interactionmodel.NewUserID("user-1"),
			PartyID: interactionmodel.NewPartyID("party-1"),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if len(got) != 2 {
			t.Fatalf("expected %d users, got %d", 2, len(got))
		}
		if got[0].ID().Value() != "user-1" {
			t.Fatalf("expected first user id %q, got %q", "user-1", got[0].ID().Value())
		}
	})

	t.Run("returns setup error when party repository is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewListPartyParticipantsService(nil, nil)
		if !errors.Is(err, ErrListPartyParticipantsPartyRepositoryNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrListPartyParticipantsPartyRepositoryNotConfigured, err)
		}
	})

	t.Run("returns setup error when query repository is missing", func(t *testing.T) {
		t.Parallel()

		_, err := NewListPartyParticipantsService(stubListPartyParticipantsPartyRepository{hasUser: true}, nil)
		if !errors.Is(err, ErrListPartyParticipantsQueryRepositoryNotConfigured) {
			t.Fatalf("expected error %v, got %v", ErrListPartyParticipantsQueryRepositoryNotConfigured, err)
		}
	})

	t.Run("returns error when user is not in party", func(t *testing.T) {
		t.Parallel()

		service, err := NewListPartyParticipantsService(
			stubListPartyParticipantsPartyRepository{hasUser: false},
			stubListPartyParticipantsQueryRepository{},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		_, err = service.ListPartyParticipants(context.Background(), ListPartyParticipantsInput{
			UserID:  interactionmodel.NewUserID("user-1"),
			PartyID: interactionmodel.NewPartyID("party-1"),
		})
		if !errors.Is(err, interactionmodel.ErrUserNotInParty) {
			t.Fatalf("expected error %v, got %v", interactionmodel.ErrUserNotInParty, err)
		}
	})

	t.Run("propagates query repository error", func(t *testing.T) {
		t.Parallel()

		expectedErr := errors.New("query failed")
		service, err := NewListPartyParticipantsService(
			stubListPartyParticipantsPartyRepository{hasUser: true},
			stubListPartyParticipantsQueryRepository{
				listPartyParticipants: func(context.Context, interactionmodel.PartyID) ([]interactionmodel.User, error) {
					return nil, expectedErr
				},
			},
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		_, err = service.ListPartyParticipants(context.Background(), ListPartyParticipantsInput{
			UserID:  interactionmodel.NewUserID("user-1"),
			PartyID: interactionmodel.NewPartyID("party-1"),
		})
		if !errors.Is(err, expectedErr) {
			t.Fatalf("expected error %v, got %v", expectedErr, err)
		}
	})
}

type stubListPartyParticipantsPartyRepository struct {
	hasUser bool
	err     error
}

func (s stubListPartyParticipantsPartyRepository) FindByID(context.Context, interactionmodel.PartyID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (s stubListPartyParticipantsPartyRepository) FindActiveByUserID(context.Context, interactionmodel.UserID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (s stubListPartyParticipantsPartyRepository) HasUser(
	context.Context,
	interactionmodel.PartyID,
	interactionmodel.UserID,
) (bool, error) {
	return s.hasUser, s.err
}

func (s stubListPartyParticipantsPartyRepository) Create(context.Context, *interactionmodel.Party) error {
	return nil
}

func (s stubListPartyParticipantsPartyRepository) Update(context.Context, *interactionmodel.Party) error {
	return nil
}

type stubListPartyParticipantsQueryRepository struct {
	listPartyParticipants func(ctx context.Context, partyID interactionmodel.PartyID) ([]interactionmodel.User, error)
}

func (s stubListPartyParticipantsQueryRepository) ListPartyParticipants(
	ctx context.Context,
	partyID interactionmodel.PartyID,
) ([]interactionmodel.User, error) {
	if s.listPartyParticipants == nil {
		return nil, nil
	}
	return s.listPartyParticipants(ctx, partyID)
}

func mustNewUser(t *testing.T, id string, name string, avatarPath string) interactionmodel.User {
	t.Helper()

	userName, err := interactionmodel.NewUserName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	var avatarPathValue *interactionmodel.AvatarPath
	if avatarPath != "" {
		value, err := interactionmodel.NewAvatarPath(avatarPath)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		avatarPathValue = &value
	}

	return interactionmodel.NewUser(
		interactionmodel.NewUserID(id),
		userName,
		avatarPathValue,
	)
}
