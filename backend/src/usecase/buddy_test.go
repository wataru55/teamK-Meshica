package usecase

import (
	"context"
	"errors"
	"testing"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

func TestCreateBuddyUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("creates buddy", func(t *testing.T) {
		t.Parallel()

		created := false
		useCase := NewCreateBuddyUseCase(stubBuddyRepository{
			create: func(_ context.Context, buddy *buddymodel.Buddy) error {
				created = true
				if got := buddy.ID().Value(); got != "buddy-1" {
					t.Fatalf("expected buddy id %q, got %q", "buddy-1", got)
				}
				userIDs := buddy.UserIDs()
				if got := userIDs[0].Value(); got != "user-1" {
					t.Fatalf("expected first user id %q, got %q", "user-1", got)
				}
				if got := userIDs[1].Value(); got != "user-2" {
					t.Fatalf("expected second user id %q, got %q", "user-2", got)
				}
				return nil
			},
		}, stubBuddyUserRepository{
			findByID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
				return mustNewCommunityUser(t, id.Value()), nil
			},
		}, stubBuddyMatchmakingRepository{
			getMatchMakingStatusByUserID: func(_ context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return mustNewBuddyMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusNone), nil
			},
		})

		buddy, err := useCase.Execute(context.Background(), CreateBuddyInput{
			BuddyID:     buddymodel.NewBuddyID("buddy-1"),
			MyUserID:    buddymodel.NewUserID("user-2"),
			BuddyUserID: buddymodel.NewUserID("user-1"),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !created {
			t.Fatal("expected buddy to be created")
		}
		if got := buddy.ID().Value(); got != "buddy-1" {
			t.Fatalf("expected buddy id %q, got %q", "buddy-1", got)
		}
	})

	t.Run("returns validation error for duplicated users", func(t *testing.T) {
		t.Parallel()

		useCase := NewCreateBuddyUseCase(stubBuddyRepository{}, stubBuddyUserRepository{
			findByID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
				return mustNewCommunityUser(t, id.Value()), nil
			},
		}, stubBuddyMatchmakingRepository{
			getMatchMakingStatusByUserID: func(_ context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return mustNewBuddyMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusNone), nil
			},
		})

		_, err := useCase.Execute(context.Background(), CreateBuddyInput{
			BuddyID:     buddymodel.NewBuddyID("buddy-1"),
			MyUserID:    buddymodel.NewUserID("user-1"),
			BuddyUserID: buddymodel.NewUserID("user-1"),
		})
		if !errors.Is(err, buddymodel.ErrDuplicatedBuddyMember) {
			t.Fatalf("expected error %v, got %v", buddymodel.ErrDuplicatedBuddyMember, err)
		}
	})

	t.Run("returns already exists when login user already has buddy", func(t *testing.T) {
		t.Parallel()

		useCase := NewCreateBuddyUseCase(stubBuddyRepository{
			findByUserID: func(_ context.Context, userID buddymodel.UserID) (*buddymodel.Buddy, error) {
				if userID.Value() == "user-1" {
					return mustNewUsecaseBuddy(t, "buddy-existing", "user-1", "user-3"), nil
				}
				return nil, nil
			},
		}, stubBuddyUserRepository{
			findByID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
				return mustNewCommunityUser(t, id.Value()), nil
			},
		}, stubBuddyMatchmakingRepository{
			getMatchMakingStatusByUserID: func(_ context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return mustNewBuddyMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusNone), nil
			},
		})

		_, err := useCase.Execute(context.Background(), CreateBuddyInput{
			BuddyID:     buddymodel.NewBuddyID("buddy-1"),
			MyUserID:    buddymodel.NewUserID("user-1"),
			BuddyUserID: buddymodel.NewUserID("user-2"),
		})
		if !errors.Is(err, ErrBuddyAlreadyExists) {
			t.Fatalf("expected error %v, got %v", ErrBuddyAlreadyExists, err)
		}
	})

	t.Run("returns failed precondition when user is waiting", func(t *testing.T) {
		t.Parallel()

		useCase := NewCreateBuddyUseCase(stubBuddyRepository{}, stubBuddyUserRepository{
			findByID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
				return mustNewCommunityUser(t, id.Value()), nil
			},
		}, stubBuddyMatchmakingRepository{
			getMatchMakingStatusByUserID: func(_ context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				if userID.Value() == "user-1" {
					return mustNewBuddyMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusWaiting), nil
				}
				return mustNewBuddyMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusNone), nil
			},
		})

		_, err := useCase.Execute(context.Background(), CreateBuddyInput{
			BuddyID:     buddymodel.NewBuddyID("buddy-1"),
			MyUserID:    buddymodel.NewUserID("user-1"),
			BuddyUserID: buddymodel.NewUserID("user-2"),
		})
		if !errors.Is(err, ErrBuddyOperationNotAllowedWhileWaiting) {
			t.Fatalf("expected error %v, got %v", ErrBuddyOperationNotAllowedWhileWaiting, err)
		}
	})

	t.Run("returns user not found when buddy target does not exist", func(t *testing.T) {
		t.Parallel()

		useCase := NewCreateBuddyUseCase(stubBuddyRepository{}, stubBuddyUserRepository{
			findByID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
				return nil, nil
			},
		}, stubBuddyMatchmakingRepository{})

		_, err := useCase.Execute(context.Background(), CreateBuddyInput{
			BuddyID:     buddymodel.NewBuddyID("buddy-1"),
			MyUserID:    buddymodel.NewUserID("user-1"),
			BuddyUserID: buddymodel.NewUserID("user-404"),
		})
		if !errors.Is(err, communitymodel.ErrUserNotFound) {
			t.Fatalf("expected error %v, got %v", communitymodel.ErrUserNotFound, err)
		}
	})

}

func TestDeleteMyBuddyUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("deletes buddy for user", func(t *testing.T) {
		t.Parallel()

		buddy := mustNewUsecaseBuddy(t, "buddy-1", "user-1", "user-2")
		deleted := false
		useCase := NewDeleteMyBuddyUseCase(stubBuddyRepository{
			findByUserID: func(_ context.Context, userID buddymodel.UserID) (*buddymodel.Buddy, error) {
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user id %q, got %q", "user-1", got)
				}
				return buddy, nil
			},
			delete: func(_ context.Context, id buddymodel.BuddyID) error {
				deleted = true
				if got := id.Value(); got != "buddy-1" {
					t.Fatalf("expected buddy id %q, got %q", "buddy-1", got)
				}
				return nil
			},
		}, stubBuddyMatchmakingRepository{
			getMatchMakingStatusByUserID: func(_ context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return mustNewBuddyMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusNone), nil
			},
		})

		if err := useCase.Execute(context.Background(), buddymodel.NewUserID("user-1")); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !deleted {
			t.Fatal("expected buddy to be deleted")
		}
	})

	t.Run("does nothing when user has no buddy", func(t *testing.T) {
		t.Parallel()

		deleted := false
		useCase := NewDeleteMyBuddyUseCase(stubBuddyRepository{
			findByUserID: func(context.Context, buddymodel.UserID) (*buddymodel.Buddy, error) {
				return nil, nil
			},
			delete: func(context.Context, buddymodel.BuddyID) error {
				deleted = true
				return nil
			},
		}, stubBuddyMatchmakingRepository{
			getMatchMakingStatusByUserID: func(_ context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return mustNewBuddyMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusNone), nil
			},
		})

		if err := useCase.Execute(context.Background(), buddymodel.NewUserID("user-1")); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if deleted {
			t.Fatal("expected delete not to be called")
		}
	})

	t.Run("returns failed precondition when user is waiting", func(t *testing.T) {
		t.Parallel()

		useCase := NewDeleteMyBuddyUseCase(stubBuddyRepository{}, stubBuddyMatchmakingRepository{
			getMatchMakingStatusByUserID: func(_ context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
				return mustNewBuddyMatchmakingStatus(t, matchmakingmodel.MatchMakingStatusWaiting), nil
			},
		})

		err := useCase.Execute(context.Background(), buddymodel.NewUserID("user-1"))
		if !errors.Is(err, ErrBuddyOperationNotAllowedWhileWaiting) {
			t.Fatalf("expected error %v, got %v", ErrBuddyOperationNotAllowedWhileWaiting, err)
		}
	})
}

func TestGetMyBuddyUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns buddy for user", func(t *testing.T) {
		t.Parallel()

		buddy := mustNewUsecaseBuddy(t, "buddy-1", "user-1", "user-2")
		useCase := NewGetMyBuddyUseCase(stubBuddyRepository{
			findByUserID: func(_ context.Context, userID buddymodel.UserID) (*buddymodel.Buddy, error) {
				if got := userID.Value(); got != "user-1" {
					t.Fatalf("expected user id %q, got %q", "user-1", got)
				}
				return buddy, nil
			},
		})

		output, err := useCase.Execute(context.Background(), buddymodel.NewUserID("user-1"))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !output.HasBuddy {
			t.Fatal("expected user to have buddy")
		}
		if output.Buddy == nil {
			t.Fatal("expected buddy to be returned")
		}
		if output.BuddyUserID == nil {
			t.Fatal("expected buddy user id to be returned")
		}
		if got := output.BuddyUserID.Value(); got != "user-2" {
			t.Fatalf("expected buddy user id %q, got %q", "user-2", got)
		}
	})

	t.Run("returns no buddy when user has no buddy", func(t *testing.T) {
		t.Parallel()

		useCase := NewGetMyBuddyUseCase(stubBuddyRepository{
			findByUserID: func(context.Context, buddymodel.UserID) (*buddymodel.Buddy, error) {
				return nil, nil
			},
		})

		output, err := useCase.Execute(context.Background(), buddymodel.NewUserID("user-1"))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if output.HasBuddy {
			t.Fatal("expected user not to have buddy")
		}
		if output.Buddy != nil {
			t.Fatal("expected buddy to be nil")
		}
		if output.BuddyUserID != nil {
			t.Fatal("expected buddy user id to be nil")
		}
	})
}

var _ buddyrepository.BuddyRepository = stubBuddyRepository{}
var _ communityrepository.UserRepository = stubBuddyUserRepository{}

type stubBuddyRepository struct {
	findByID     func(ctx context.Context, id buddymodel.BuddyID) (*buddymodel.Buddy, error)
	findByUserID func(ctx context.Context, userID buddymodel.UserID) (*buddymodel.Buddy, error)
	create       func(ctx context.Context, buddy *buddymodel.Buddy) error
	delete       func(ctx context.Context, id buddymodel.BuddyID) error
}

type stubBuddyUserRepository struct {
	findByID func(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error)
	save     func(ctx context.Context, user *communitymodel.User) error
}

func (s stubBuddyUserRepository) FindByID(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
	if s.findByID == nil {
		return nil, nil
	}
	return s.findByID(ctx, id)
}

func (s stubBuddyUserRepository) Save(ctx context.Context, user *communitymodel.User) error {
	if s.save == nil {
		return nil
	}
	return s.save(ctx, user)
}

func (s stubBuddyRepository) FindByID(ctx context.Context, id buddymodel.BuddyID) (*buddymodel.Buddy, error) {
	if s.findByID == nil {
		return nil, nil
	}
	return s.findByID(ctx, id)
}

func (s stubBuddyRepository) FindByUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.Buddy, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func (s stubBuddyRepository) Create(ctx context.Context, buddy *buddymodel.Buddy) error {
	if s.create == nil {
		return nil
	}
	return s.create(ctx, buddy)
}

func (s stubBuddyRepository) Delete(ctx context.Context, id buddymodel.BuddyID) error {
	if s.delete == nil {
		return nil
	}
	return s.delete(ctx, id)
}

func mustNewUsecaseBuddy(t *testing.T, buddyID string, userID1 string, userID2 string) *buddymodel.Buddy {
	t.Helper()

	buddy, err := buddymodel.NewBuddy(
		buddymodel.NewBuddyID(buddyID),
		[]buddymodel.UserID{
			buddymodel.NewUserID(userID1),
			buddymodel.NewUserID(userID2),
		},
	)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return buddy
}

func mustNewCommunityUser(t *testing.T, userID string) *communitymodel.User {
	t.Helper()

	name, err := communitymodel.NewUserName("Meshica Taro")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	email, err := communitymodel.NewEmail("taro@example.com")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return communitymodel.NewUser(
		communitymodelUserID(t, userID),
		communitymodel.NewOrganizationID("org-1"),
		name,
		email,
		nil,
		communitymodel.NewActiveStatus(true),
		nil,
	)
}

var _ matchmakingrepository.MatchmakingRepository = stubBuddyMatchmakingRepository{}

type stubBuddyMatchmakingRepository struct {
	getMatchMakingStatusByUserID    func(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error)
	updateMatchMakingStatusByUserID func(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error
	findActivePartyByUserID         func(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
	findActivePartyByUserIDSince    func(ctx context.Context, userID matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error)
	countWaitingUsers               func(ctx context.Context) (uint32, error)
}

func (s stubBuddyMatchmakingRepository) GetMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
	if s.getMatchMakingStatusByUserID == nil {
		return matchmakingmodel.MatchMakingStatus{}, nil
	}
	return s.getMatchMakingStatusByUserID(ctx, userID)
}

func (s stubBuddyMatchmakingRepository) UpdateMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error {
	if s.updateMatchMakingStatusByUserID == nil {
		return nil
	}
	return s.updateMatchMakingStatusByUserID(ctx, userID, status)
}

func (s stubBuddyMatchmakingRepository) FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserID == nil {
		return nil, nil
	}
	return s.findActivePartyByUserID(ctx, userID)
}

func (s stubBuddyMatchmakingRepository) FindActivePartyByUserIDSince(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (*matchmakingmodel.PartyID, error) {
	if s.findActivePartyByUserIDSince == nil {
		return nil, nil
	}
	return s.findActivePartyByUserIDSince(ctx, userID, since)
}

func (s stubBuddyMatchmakingRepository) CountWaitingUsers(ctx context.Context) (uint32, error) {
	if s.countWaitingUsers == nil {
		return 0, nil
	}
	return s.countWaitingUsers(ctx)
}

func mustNewBuddyMatchmakingStatus(t *testing.T, value string) matchmakingmodel.MatchMakingStatus {
	t.Helper()
	status, err := matchmakingmodel.NewMatchMakingStatus(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return status
}
