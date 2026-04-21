package service

import (
	"context"
	"errors"
	"testing"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

func TestEnsureUserBelongsToParty(t *testing.T) {
	t.Parallel()

	t.Run("returns nil when user belongs to party", func(t *testing.T) {
		t.Parallel()

		svc := NewPartyUserMembershipService(&stubPartyRepository{hasUser: true})

		err := svc.EnsureUserBelongsToParty(
			context.Background(),
			interactionmodel.NewPartyID("party-1"),
			interactionmodel.NewUserID("user-1"),
		)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("returns error when party lookup fails", func(t *testing.T) {
		t.Parallel()

		svc := NewPartyUserMembershipService(&stubPartyRepository{err: interactionmodel.ErrPartyNotFound})

		err := svc.EnsureUserBelongsToParty(
			context.Background(),
			interactionmodel.NewPartyID("party-1"),
			interactionmodel.NewUserID("user-1"),
		)
		if !errors.Is(err, interactionmodel.ErrPartyNotFound) {
			t.Fatalf("expected error %v, got %v", interactionmodel.ErrPartyNotFound, err)
		}
	})

	t.Run("returns error when user does not belong to party", func(t *testing.T) {
		t.Parallel()

		svc := NewPartyUserMembershipService(&stubPartyRepository{hasUser: false})

		err := svc.EnsureUserBelongsToParty(
			context.Background(),
			interactionmodel.NewPartyID("party-1"),
			interactionmodel.NewUserID("user-1"),
		)
		if !errors.Is(err, interactionmodel.ErrUserNotInParty) {
			t.Fatalf("expected error %v, got %v", interactionmodel.ErrUserNotInParty, err)
		}
	})
}

type stubPartyRepository struct {
	hasUser bool
	err     error
}

func (r *stubPartyRepository) FindByID(ctx context.Context, id interactionmodel.PartyID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (r *stubPartyRepository) FindActiveByUserID(ctx context.Context, userID interactionmodel.UserID) (*interactionmodel.Party, error) {
	return nil, nil
}

func (r *stubPartyRepository) HasUser(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	userID interactionmodel.UserID,
) (bool, error) {
	return r.hasUser, r.err
}

func (r *stubPartyRepository) Create(ctx context.Context, party *interactionmodel.Party) error {
	return nil
}

func (r *stubPartyRepository) Update(ctx context.Context, party *interactionmodel.Party) error {
	return nil
}
