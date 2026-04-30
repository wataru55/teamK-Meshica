package usecase

import (
	"context"
	"errors"
	"testing"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
)

func TestGetMyBuddyInviteCodeUseCaseExecute(t *testing.T) {
	t.Parallel()

	now := time.Date(2026, 4, 27, 10, 0, 0, 0, time.UTC)
	created := false
	useCase := &getMyBuddyInviteCodeUseCase{
		repository: stubBuddyInviteRepository{
			findReusableByOwnerUserID: func(_ context.Context, userID buddymodel.UserID) (*buddymodel.BuddyInvite, error) {
				if userID.Value() != "user-1" {
					t.Fatalf("expected reusable lookup user id %q, got %q", "user-1", userID.Value())
				}
				return nil, nil
			},
			create: func(_ context.Context, invite *buddymodel.BuddyInvite) error {
				created = true
				if invite.OwnerUserID().Value() != "user-1" {
					t.Fatalf("expected owner user id %q, got %q", "user-1", invite.OwnerUserID().Value())
				}
				if invite.Code() != "8A2F93" {
					t.Fatalf("expected invite code %q, got %q", "8A2F93", invite.Code())
				}
				if !invite.ExpiresAt().Equal(now.Add(10 * time.Minute)) {
					t.Fatalf("expected expires_at %v, got %v", now.Add(10*time.Minute), invite.ExpiresAt())
				}
				return nil
			},
		},
		codeGenerator: fixedBuddyInviteCodeGenerator{code: "8A2F93"},
		now:           func() time.Time { return now },
		ttl:           10 * time.Minute,
	}

	output, err := useCase.Execute(context.Background(), buddymodel.NewUserID("user-1"))
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if !created {
		t.Fatal("expected invite to be created")
	}
	if output.Code != "8A2F93" {
		t.Fatalf("expected code %q, got %q", "8A2F93", output.Code)
	}
	if !output.ExpiresAt.Equal(now.Add(10 * time.Minute)) {
		t.Fatalf("expected expires_at %v, got %v", now.Add(10*time.Minute), output.ExpiresAt)
	}
}

func TestGetMyBuddyInviteCodeUseCaseExecuteReturnsReusableInvite(t *testing.T) {
	t.Parallel()

	expiresAt := time.Date(2026, 4, 27, 10, 10, 0, 0, time.UTC)
	created := false
	useCase := &getMyBuddyInviteCodeUseCase{
		repository: stubBuddyInviteRepository{
			findReusableByOwnerUserID: func(_ context.Context, userID buddymodel.UserID) (*buddymodel.BuddyInvite, error) {
				if userID.Value() != "user-1" {
					t.Fatalf("expected reusable lookup user id %q, got %q", "user-1", userID.Value())
				}
				return buddymodel.NewBuddyInvite(
					buddymodel.NewBuddyInviteID("invite-1"),
					"8A2F93",
					buddymodel.NewUserID("user-1"),
					expiresAt,
					nil,
				), nil
			},
			create: func(context.Context, *buddymodel.BuddyInvite) error {
				created = true
				return nil
			},
		},
		codeGenerator: fixedBuddyInviteCodeGenerator{code: "FFFFFF"},
		now:           time.Now,
		ttl:           10 * time.Minute,
	}

	output, err := useCase.Execute(context.Background(), buddymodel.NewUserID("user-1"))
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if created {
		t.Fatal("expected reusable invite to skip create")
	}
	if output.Code != "8A2F93" {
		t.Fatalf("expected code %q, got %q", "8A2F93", output.Code)
	}
	if !output.ExpiresAt.Equal(expiresAt) {
		t.Fatalf("expected expires_at %v, got %v", expiresAt, output.ExpiresAt)
	}
}

func TestCreateBuddyByInviteCodeUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("creates buddy and consumes invite", func(t *testing.T) {
		t.Parallel()

		now := time.Date(2026, 4, 27, 10, 0, 0, 0, time.UTC)
		invite := buddymodel.NewBuddyInvite(
			buddymodel.NewBuddyInviteID("invite-1"),
			"8A2F93",
			buddymodel.NewUserID("owner-user"),
			now.Add(time.Minute),
			nil,
		)
		consumed := false
		useCase := &createBuddyByInviteCodeUseCase{
			inviteRepository: stubBuddyInviteRepository{
				findByCode: func(_ context.Context, code string) (*buddymodel.BuddyInvite, error) {
					if code != "8A2F93" {
						t.Fatalf("expected normalized code %q, got %q", "8A2F93", code)
					}
					return invite, nil
				},
				consume: func(_ context.Context, inviteID buddymodel.BuddyInviteID) error {
					consumed = true
					if inviteID.Value() != "invite-1" {
						t.Fatalf("expected invite id %q, got %q", "invite-1", inviteID.Value())
					}
					return nil
				},
			},
			createBuddyUseCase: stubCreateBuddyUseCase{
				execute: func(_ context.Context, input CreateBuddyInput) (*buddymodel.Buddy, error) {
					if input.MyUserID.Value() != "login-user" {
						t.Fatalf("expected my user id %q, got %q", "login-user", input.MyUserID.Value())
					}
					if input.BuddyUserID.Value() != "owner-user" {
						t.Fatalf("expected buddy user id %q, got %q", "owner-user", input.BuddyUserID.Value())
					}
					return buddymodel.NewBuddy(input.BuddyID, []buddymodel.UserID{input.MyUserID, input.BuddyUserID})
				},
			},
			now: func() time.Time { return now },
		}

		buddy, err := useCase.Execute(context.Background(), CreateBuddyByInviteCodeInput{
			Code:     " 8a2f93 ",
			MyUserID: buddymodel.NewUserID("login-user"),
			BuddyID:  buddymodel.NewBuddyID("buddy-1"),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if buddy.ID().Value() != "buddy-1" {
			t.Fatalf("expected buddy id %q, got %q", "buddy-1", buddy.ID().Value())
		}
		if !consumed {
			t.Fatal("expected invite to be consumed")
		}
	})

	t.Run("returns invalid argument for malformed code", func(t *testing.T) {
		t.Parallel()

		useCase := &createBuddyByInviteCodeUseCase{
			inviteRepository:   stubBuddyInviteRepository{},
			createBuddyUseCase: stubCreateBuddyUseCase{},
			now:                time.Now,
		}

		_, err := useCase.Execute(context.Background(), CreateBuddyByInviteCodeInput{
			Code:     "ZZZZZZ",
			MyUserID: buddymodel.NewUserID("login-user"),
			BuddyID:  buddymodel.NewBuddyID("buddy-1"),
		})
		if !errors.Is(err, ErrInvalidBuddyInviteCode) {
			t.Fatalf("expected error %v, got %v", ErrInvalidBuddyInviteCode, err)
		}
	})

	t.Run("returns expired error", func(t *testing.T) {
		t.Parallel()

		now := time.Date(2026, 4, 27, 10, 0, 0, 0, time.UTC)
		useCase := &createBuddyByInviteCodeUseCase{
			inviteRepository: stubBuddyInviteRepository{
				findByCode: func(context.Context, string) (*buddymodel.BuddyInvite, error) {
					return buddymodel.NewBuddyInvite(
						buddymodel.NewBuddyInviteID("invite-1"),
						"8A2F93",
						buddymodel.NewUserID("owner-user"),
						now.Add(-time.Second),
						nil,
					), nil
				},
			},
			createBuddyUseCase: stubCreateBuddyUseCase{},
			now:                func() time.Time { return now },
		}

		_, err := useCase.Execute(context.Background(), CreateBuddyByInviteCodeInput{
			Code:     "8A2F93",
			MyUserID: buddymodel.NewUserID("login-user"),
			BuddyID:  buddymodel.NewBuddyID("buddy-1"),
		})
		if !errors.Is(err, ErrExpiredBuddyInviteCode) {
			t.Fatalf("expected error %v, got %v", ErrExpiredBuddyInviteCode, err)
		}
	})
}

type stubBuddyInviteRepository struct {
	findByCode                func(context.Context, string) (*buddymodel.BuddyInvite, error)
	findReusableByOwnerUserID func(context.Context, buddymodel.UserID) (*buddymodel.BuddyInvite, error)
	create                    func(context.Context, *buddymodel.BuddyInvite) error
	consume                   func(context.Context, buddymodel.BuddyInviteID) error
}

func (s stubBuddyInviteRepository) FindByCode(ctx context.Context, code string) (*buddymodel.BuddyInvite, error) {
	if s.findByCode == nil {
		return nil, nil
	}
	return s.findByCode(ctx, code)
}

func (s stubBuddyInviteRepository) FindReusableByOwnerUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.BuddyInvite, error) {
	if s.findReusableByOwnerUserID == nil {
		return nil, nil
	}
	return s.findReusableByOwnerUserID(ctx, userID)
}

func (s stubBuddyInviteRepository) Create(ctx context.Context, invite *buddymodel.BuddyInvite) error {
	if s.create == nil {
		return nil
	}
	return s.create(ctx, invite)
}

func (s stubBuddyInviteRepository) Consume(ctx context.Context, inviteID buddymodel.BuddyInviteID) error {
	if s.consume == nil {
		return nil
	}
	return s.consume(ctx, inviteID)
}

type fixedBuddyInviteCodeGenerator struct {
	code string
	err  error
}

func (g fixedBuddyInviteCodeGenerator) Generate() (string, error) {
	return g.code, g.err
}

type stubCreateBuddyUseCase struct {
	execute func(context.Context, CreateBuddyInput) (*buddymodel.Buddy, error)
}

func (s stubCreateBuddyUseCase) Execute(ctx context.Context, input CreateBuddyInput) (*buddymodel.Buddy, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, input)
}
