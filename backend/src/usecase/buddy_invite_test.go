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
	locationUpdated := false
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
		locationRepo: stubBuddyLocationRepository{
			updateUserLocation: func(_ context.Context, userID buddymodel.UserID, latitude float64, longitude float64) error {
				locationUpdated = true
				if userID.Value() != "user-1" {
					t.Fatalf("expected location user id %q, got %q", "user-1", userID.Value())
				}
				if latitude != 35.0 || longitude != 139.0 {
					t.Fatalf("expected location (%v, %v), got (%v, %v)", 35.0, 139.0, latitude, longitude)
				}
				return nil
			},
		},
		codeGenerator: fixedBuddyInviteCodeGenerator{code: "8A2F93"},
		now:           func() time.Time { return now },
		ttl:           10 * time.Minute,
	}

	output, err := useCase.Execute(context.Background(), GetMyBuddyInviteCodeInput{
		OwnerUserID: buddymodel.NewUserID("user-1"),
		Latitude:    35.0,
		Longitude:   139.0,
	})
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if !locationUpdated {
		t.Fatal("expected location to be updated")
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
		locationRepo: stubBuddyLocationRepository{
			updateUserLocation: func(context.Context, buddymodel.UserID, float64, float64) error {
				return nil
			},
		},
		codeGenerator: fixedBuddyInviteCodeGenerator{code: "FFFFFF"},
		now:           time.Now,
		ttl:           10 * time.Minute,
	}

	output, err := useCase.Execute(context.Background(), GetMyBuddyInviteCodeInput{
		OwnerUserID: buddymodel.NewUserID("user-1"),
		Latitude:    35.0,
		Longitude:   139.0,
	})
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
		failureUpserted := false
		failureCleared := false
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
			locationRepository: stubBuddyLocationRepository{
				updateUserLocation: func(_ context.Context, userID buddymodel.UserID, latitude float64, longitude float64) error {
					if userID.Value() != "login-user" {
						t.Fatalf("expected location user id %q, got %q", "login-user", userID.Value())
					}
					if latitude != 35.0 || longitude != 139.0 {
						t.Fatalf("expected location (%v, %v), got (%v, %v)", 35.0, 139.0, latitude, longitude)
					}
					return nil
				},
				isBuddyDistanceSatisfied: func(_ context.Context, userID buddymodel.UserID, otherUserID buddymodel.UserID, meters float64) (*bool, error) {
					if userID.Value() != "owner-user" || otherUserID.Value() != "login-user" {
						t.Fatalf("unexpected distance users: %q, %q", userID.Value(), otherUserID.Value())
					}
					if meters != 2000 {
						t.Fatalf("expected distance limit %v, got %v", 2000.0, meters)
					}
					within := true
					return &within, nil
				},
			},
			failureRepository: stubBuddyStatusFailureRepository{
				upsert: func(context.Context, *buddymodel.BuddyStatusFailure) error {
					failureUpserted = true
					return nil
				},
				clearByUserID: func(_ context.Context, userID buddymodel.UserID) error {
					failureCleared = true
					if userID.Value() != "owner-user" {
						t.Fatalf("expected clear failure user id %q, got %q", "owner-user", userID.Value())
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
			Code:      " 8a2f93 ",
			MyUserID:  buddymodel.NewUserID("login-user"),
			BuddyID:   buddymodel.NewBuddyID("buddy-1"),
			Latitude:  35.0,
			Longitude: 139.0,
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
		if failureUpserted {
			t.Fatal("expected failure status not to be upserted")
		}
		if !failureCleared {
			t.Fatal("expected previous failure status to be cleared")
		}
	})

	t.Run("returns invalid argument for malformed code", func(t *testing.T) {
		t.Parallel()

		useCase := &createBuddyByInviteCodeUseCase{
			inviteRepository: stubBuddyInviteRepository{},
			locationRepository: stubBuddyLocationRepository{
				updateUserLocation: func(context.Context, buddymodel.UserID, float64, float64) error {
					return nil
				},
			},
			createBuddyUseCase: stubCreateBuddyUseCase{},
			now:                time.Now,
		}

		_, err := useCase.Execute(context.Background(), CreateBuddyByInviteCodeInput{
			Code:      "ZZZZZZ",
			MyUserID:  buddymodel.NewUserID("login-user"),
			BuddyID:   buddymodel.NewBuddyID("buddy-1"),
			Latitude:  35.0,
			Longitude: 139.0,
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
			locationRepository: stubBuddyLocationRepository{
				updateUserLocation: func(context.Context, buddymodel.UserID, float64, float64) error {
					return nil
				},
			},
			createBuddyUseCase: stubCreateBuddyUseCase{},
			now:                func() time.Time { return now },
		}

		_, err := useCase.Execute(context.Background(), CreateBuddyByInviteCodeInput{
			Code:      "8A2F93",
			MyUserID:  buddymodel.NewUserID("login-user"),
			BuddyID:   buddymodel.NewBuddyID("buddy-1"),
			Latitude:  35.0,
			Longitude: 139.0,
		})
		if !errors.Is(err, ErrExpiredBuddyInviteCode) {
			t.Fatalf("expected error %v, got %v", ErrExpiredBuddyInviteCode, err)
		}
	})

	t.Run("returns too far and upserts failure status for owner only", func(t *testing.T) {
		t.Parallel()

		now := time.Date(2026, 4, 27, 10, 0, 0, 0, time.UTC)
		invite := buddymodel.NewBuddyInvite(
			buddymodel.NewBuddyInviteID("invite-1"),
			"8A2F93",
			buddymodel.NewUserID("owner-user"),
			now.Add(time.Minute),
			nil,
		)
		createBuddyCalled := false
		consumeCalled := false
		failureUpserted := false
		useCase := &createBuddyByInviteCodeUseCase{
			inviteRepository: stubBuddyInviteRepository{
				findByCode: func(context.Context, string) (*buddymodel.BuddyInvite, error) {
					return invite, nil
				},
				consume: func(context.Context, buddymodel.BuddyInviteID) error {
					consumeCalled = true
					return nil
				},
			},
			locationRepository: stubBuddyLocationRepository{
				updateUserLocation: func(context.Context, buddymodel.UserID, float64, float64) error {
					return nil
				},
				isBuddyDistanceSatisfied: func(context.Context, buddymodel.UserID, buddymodel.UserID, float64) (*bool, error) {
					within := false
					return &within, nil
				},
			},
			failureRepository: stubBuddyStatusFailureRepository{
				upsert: func(_ context.Context, failure *buddymodel.BuddyStatusFailure) error {
					failureUpserted = true
					if failure.UserID().Value() != "owner-user" {
						t.Fatalf("expected failure user id %q, got %q", "owner-user", failure.UserID().Value())
					}
					if failure.RelatedUserID() == nil || failure.RelatedUserID().Value() != "login-user" {
						t.Fatalf("expected related user id %q, got %v", "login-user", failure.RelatedUserID())
					}
					return nil
				},
			},
			createBuddyUseCase: stubCreateBuddyUseCase{
				execute: func(context.Context, CreateBuddyInput) (*buddymodel.Buddy, error) {
					createBuddyCalled = true
					return nil, nil
				},
			},
			now: func() time.Time { return now },
		}

		_, err := useCase.Execute(context.Background(), CreateBuddyByInviteCodeInput{
			Code:      "8A2F93",
			MyUserID:  buddymodel.NewUserID("login-user"),
			BuddyID:   buddymodel.NewBuddyID("buddy-1"),
			Latitude:  35.0,
			Longitude: 139.0,
		})
		if !errors.Is(err, ErrBuddyLocationTooFar) {
			t.Fatalf("expected error %v, got %v", ErrBuddyLocationTooFar, err)
		}
		if !failureUpserted {
			t.Fatal("expected failure status to be upserted")
		}
		if createBuddyCalled {
			t.Fatal("expected buddy not to be created")
		}
		if consumeCalled {
			t.Fatal("expected invite not to be consumed")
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

type stubBuddyLocationRepository struct {
	updateUserLocation       func(context.Context, buddymodel.UserID, float64, float64) error
	hasBuddyAndLocation      func(context.Context, buddymodel.UserID) (bool, error)
	isBuddyDistanceSatisfied func(context.Context, buddymodel.UserID, buddymodel.UserID, float64) (*bool, error)
}

func (s stubBuddyLocationRepository) UpdateUserLocation(ctx context.Context, userID buddymodel.UserID, latitude float64, longitude float64) error {
	if s.updateUserLocation == nil {
		return nil
	}
	return s.updateUserLocation(ctx, userID, latitude, longitude)
}

func (s stubBuddyLocationRepository) HasBuddyAndLocation(ctx context.Context, userID buddymodel.UserID) (bool, error) {
	if s.hasBuddyAndLocation == nil {
		return false, nil
	}
	return s.hasBuddyAndLocation(ctx, userID)
}

func (s stubBuddyLocationRepository) IsBuddyDistanceSatisfied(ctx context.Context, userID buddymodel.UserID, otherUserID buddymodel.UserID, meters float64) (*bool, error) {
	if s.isBuddyDistanceSatisfied == nil {
		within := true
		return &within, nil
	}
	return s.isBuddyDistanceSatisfied(ctx, userID, otherUserID, meters)
}

type stubBuddyStatusFailureRepository struct {
	upsert        func(context.Context, *buddymodel.BuddyStatusFailure) error
	findByUserID  func(context.Context, buddymodel.UserID) (*buddymodel.BuddyStatusFailure, error)
	clearByUserID func(context.Context, buddymodel.UserID) error
}

func (s stubBuddyStatusFailureRepository) Upsert(ctx context.Context, failure *buddymodel.BuddyStatusFailure) error {
	if s.upsert == nil {
		return nil
	}
	return s.upsert(ctx, failure)
}

func (s stubBuddyStatusFailureRepository) FindByUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.BuddyStatusFailure, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func (s stubBuddyStatusFailureRepository) ClearByUserID(ctx context.Context, userID buddymodel.UserID) error {
	if s.clearByUserID == nil {
		return nil
	}
	return s.clearByUserID(ctx, userID)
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
