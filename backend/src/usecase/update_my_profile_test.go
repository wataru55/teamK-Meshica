package usecase

import (
	"context"
	"errors"
	"testing"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

func TestUpdateMyProfileUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("updates user and saves it", func(t *testing.T) {
		t.Parallel()

		user := newUsecaseTestUser(t, "user-1", "org-1", "Before Name", "before bio", true)
		organization := newUsecaseTestOrganization(t, "org-1", "新卒研修")
		name, err := communitymodel.NewUserName("After Name")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		bio, err := communitymodel.NewUserBio("after bio")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		saved := false
		useCase := NewUpdateMyProfileUseCase(
			stubUserRepository{
				findByID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
					if id.Value() != "user-1" {
						t.Fatalf("expected user id %q, got %q", "user-1", id.Value())
					}
					return user, nil
				},
				save: func(_ context.Context, got *communitymodel.User) error {
					saved = true
					if got != user {
						t.Fatal("expected saved user to be the same instance")
					}
					return nil
				},
			},
			stubOrganizationRepository{
				findByID: func(_ context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error) {
					if id.Value() != "org-1" {
						t.Fatalf("expected org id %q, got %q", "org-1", id.Value())
					}
					return organization, nil
				},
			},
		)

		profile, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-1"),
			Name:   &name,
			Bio:    &bio,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !saved {
			t.Fatal("expected user to be saved")
		}
		if got := profile.User.Name().Value(); got != "After Name" {
			t.Fatalf("expected name %q, got %q", "After Name", got)
		}
		if got := profile.User.Bio().Value(); got != "after bio" {
			t.Fatalf("expected bio %q, got %q", "after bio", got)
		}
		if profile.Organization != organization {
			t.Fatal("expected organization to be returned")
		}
	})

	t.Run("returns not found when user does not exist", func(t *testing.T) {
		t.Parallel()

		useCase := NewUpdateMyProfileUseCase(
			stubUserRepository{
				findByID: func(context.Context, communitymodel.UserID) (*communitymodel.User, error) {
					return nil, nil
				},
			},
			nil,
		)

		_, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-404"),
		})
		if !errors.Is(err, communitymodel.ErrUserNotFound) {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("returns internal setup error when repository is missing", func(t *testing.T) {
		t.Parallel()

		useCase := NewUpdateMyProfileUseCase(nil, nil)

		_, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-1"),
		})
		if !errors.Is(err, ErrUserRepositoryNotConfigured) {
			t.Fatalf("unexpected error: %v", err)
		}
	})
}

type stubUserRepository struct {
	findByID func(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error)
	save     func(ctx context.Context, user *communitymodel.User) error
}

func (s stubUserRepository) FindByID(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
	if s.findByID == nil {
		return nil, nil
	}
	return s.findByID(ctx, id)
}

func (s stubUserRepository) Save(ctx context.Context, user *communitymodel.User) error {
	if s.save == nil {
		return nil
	}
	return s.save(ctx, user)
}

type stubOrganizationRepository struct {
	findByID func(ctx context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error)
}

func (s stubOrganizationRepository) FindByID(ctx context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error) {
	if s.findByID == nil {
		return nil, nil
	}
	return s.findByID(ctx, id)
}

func newUsecaseTestUser(t *testing.T, userID, organizationID, name, bio string, isActive bool) *communitymodel.User {
	t.Helper()

	userName, err := communitymodel.NewUserName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	email, err := communitymodel.NewEmail("test@example.com")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	userBio, err := communitymodel.NewUserBio(bio)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return communitymodel.NewUser(
		communitymodelUserID(t, userID),
		communitymodel.NewOrganizationID(organizationID),
		userName,
		email,
		nil,
		communitymodel.NewActiveStatus(isActive),
		&userBio,
	)
}

func communitymodelUserID(t *testing.T, value string) communitymodel.UserID {
	t.Helper()

	id, err := communitymodel.NewUserID(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return id
}

func newUsecaseTestOrganization(t *testing.T, organizationID, name string) *communitymodel.Organization {
	t.Helper()

	orgName, err := communitymodel.NewOrganizationName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return communitymodel.NewOrganization(
		communitymodel.NewOrganizationID(organizationID),
		orgName,
	)
}
