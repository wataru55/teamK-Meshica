package usecase

import (
	"context"
	"errors"
	"testing"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

func TestGetUserProfileUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns profile when login user belongs to same organization", func(t *testing.T) {
		t.Parallel()

		loginUser := newUsecaseTestUser(t, "login-user", "org-1", "Login User", "bio", true)
		targetProfile := newTestUsecaseUserProfile(t, "target-user", "org-1", "Target User", "新卒研修")

		useCase := NewGetUserProfileUseCase(
			stubUserProfileQueryRepository{
				findByUserID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.UserProfile, error) {
					if got := id.Value(); got != "target-user" {
						t.Fatalf("expected target user id %q, got %q", "target-user", got)
					}
					return targetProfile, nil
				},
			},
			stubUserRepository{
				findByID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
					if got := id.Value(); got != "login-user" {
						t.Fatalf("expected login user id %q, got %q", "login-user", got)
					}
					return loginUser, nil
				},
			},
		)

		profile, err := useCase.Execute(context.Background(), GetUserProfileInput{
			LoginUserID: communitymodelUserID(t, "login-user"),
			UserID:      communitymodelUserID(t, "target-user"),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if profile != targetProfile {
			t.Fatal("expected profile to be returned as-is")
		}
	})

	t.Run("returns forbidden when target user belongs to different organization", func(t *testing.T) {
		t.Parallel()

		loginUser := newUsecaseTestUser(t, "login-user", "org-1", "Login User", "bio", true)
		targetProfile := newTestUsecaseUserProfile(t, "target-user", "org-2", "Target User", "別組織")

		useCase := NewGetUserProfileUseCase(
			stubUserProfileQueryRepository{
				findByUserID: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.UserProfile, error) {
					return targetProfile, nil
				},
			},
			stubUserRepository{
				findByID: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.User, error) {
					return loginUser, nil
				},
			},
		)

		_, err := useCase.Execute(context.Background(), GetUserProfileInput{
			LoginUserID: communitymodelUserID(t, "login-user"),
			UserID:      communitymodelUserID(t, "target-user"),
		})
		if !errors.Is(err, communitymodel.ErrUserProfileForbidden) {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("returns unauthenticated source error when login user does not exist", func(t *testing.T) {
		t.Parallel()

		useCase := NewGetUserProfileUseCase(
			stubUserProfileQueryRepository{},
			stubUserRepository{
				findByID: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.User, error) {
					return nil, nil
				},
			},
		)

		_, err := useCase.Execute(context.Background(), GetUserProfileInput{
			LoginUserID: communitymodelUserID(t, "login-user"),
			UserID:      communitymodelUserID(t, "target-user"),
		})
		if !errors.Is(err, communitymodel.ErrUserNotFound) {
			t.Fatalf("unexpected error: %v", err)
		}
	})
}

type stubUserProfileQueryRepository struct {
	findByUserID func(ctx context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error)
}

func (s stubUserProfileQueryRepository) FindByUserID(ctx context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func newTestUsecaseUserProfile(t *testing.T, userID, organizationID, name, organizationName string) *communitymodel.UserProfile {
	t.Helper()

	user := newUsecaseTestUser(t, userID, organizationID, name, "bio", true)
	organization := newUsecaseTestOrganization(t, organizationID, organizationName)

	return &communitymodel.UserProfile{
		User:         user,
		Organization: organization,
	}
}
