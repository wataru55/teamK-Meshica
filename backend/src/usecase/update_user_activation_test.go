package usecase

import (
	"context"
	"errors"
	"testing"

	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
)

func TestUpdateUserActivationUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("allows system admin to update user in any organization", func(t *testing.T) {
		t.Parallel()

		executor := newUpdateUserActivationAdminUser(t, "550e8400-e29b-41d4-a716-446655440012", "550e8400-e29b-41d4-a716-446655440112", true, false)
		target := newUpdateUserActivationAdminUser(t, "550e8400-e29b-41d4-a716-446655440013", "550e8400-e29b-41d4-a716-446655440113", false, false)
		nextActiveStatus := adminmodel.NewActiveStatus(false)
		updateCalled := false
		useCase := NewUpdateUserActivationUseCase(updateUserActivationUserRepositoryStub{
			findByUserID: func(_ context.Context, userID adminmodel.UserID) (*adminmodel.User, error) {
				if userID.Equal(executor.ID()) {
					return executor, nil
				}
				if userID.Equal(target.ID()) {
					return target, nil
				}
				return nil, nil
			},
			findByUserIDAndOrganizationID: func(context.Context, adminmodel.UserID, adminmodel.OrganizationID) (*adminmodel.User, error) {
				t.Fatal("unexpected FindByUserIDAndOrganizationID call")
				return nil, nil
			},
			update: func(_ context.Context, user *adminmodel.User) error {
				updateCalled = true
				if !user.ID().Equal(target.ID()) {
					t.Fatalf("expected target user id %q, got %q", target.ID().Value(), user.ID().Value())
				}
				if user.IsActive().Value() {
					t.Fatal("expected target user to be inactive")
				}
				return nil
			},
		})

		err := useCase.Execute(context.Background(), UpdateUserActivationInput{
			ExecutorUserID: executor.ID(),
			UserID:         target.ID(),
			IsActive:       nextActiveStatus,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !updateCalled {
			t.Fatal("expected Update to be called")
		}
	})

	t.Run("allows organization admin to update user in own organization", func(t *testing.T) {
		t.Parallel()

		executor := newUpdateUserActivationAdminUser(t, "550e8400-e29b-41d4-a716-446655440014", "550e8400-e29b-41d4-a716-446655440114", false, true)
		target := newUpdateUserActivationAdminUser(t, "550e8400-e29b-41d4-a716-446655440015", executor.OrganizationID().Value(), false, false)
		nextActiveStatus := adminmodel.NewActiveStatus(false)
		updateCalled := false
		useCase := NewUpdateUserActivationUseCase(updateUserActivationUserRepositoryStub{
			findByUserID: func(_ context.Context, userID adminmodel.UserID) (*adminmodel.User, error) {
				if userID.Equal(executor.ID()) {
					return executor, nil
				}
				t.Fatalf("unexpected FindByUserID user id %q", userID.Value())
				return nil, nil
			},
			findByUserIDAndOrganizationID: func(_ context.Context, userID adminmodel.UserID, organizationID adminmodel.OrganizationID) (*adminmodel.User, error) {
				if !userID.Equal(target.ID()) {
					t.Fatalf("expected target user id %q, got %q", target.ID().Value(), userID.Value())
				}
				if !organizationID.Equal(executor.OrganizationID()) {
					t.Fatalf("expected organization id %q, got %q", executor.OrganizationID().Value(), organizationID.Value())
				}
				return target, nil
			},
			update: func(_ context.Context, user *adminmodel.User) error {
				updateCalled = true
				if !user.ID().Equal(target.ID()) {
					t.Fatalf("expected target user id %q, got %q", target.ID().Value(), user.ID().Value())
				}
				if user.IsActive().Value() {
					t.Fatal("expected target user to be inactive")
				}
				return nil
			},
		})

		err := useCase.Execute(context.Background(), UpdateUserActivationInput{
			ExecutorUserID: executor.ID(),
			UserID:         target.ID(),
			IsActive:       nextActiveStatus,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !updateCalled {
			t.Fatal("expected Update to be called")
		}
	})

	t.Run("returns not found when organization admin updates user outside own organization", func(t *testing.T) {
		t.Parallel()

		executor := newUpdateUserActivationAdminUser(t, "550e8400-e29b-41d4-a716-446655440016", "550e8400-e29b-41d4-a716-446655440116", false, true)
		targetID := mustNewUpdateUserActivationAdminUserID(t, "550e8400-e29b-41d4-a716-446655440017")
		useCase := NewUpdateUserActivationUseCase(updateUserActivationUserRepositoryStub{
			findByUserID: func(_ context.Context, userID adminmodel.UserID) (*adminmodel.User, error) {
				if userID.Equal(executor.ID()) {
					return executor, nil
				}
				return nil, nil
			},
			findByUserIDAndOrganizationID: func(_ context.Context, userID adminmodel.UserID, organizationID adminmodel.OrganizationID) (*adminmodel.User, error) {
				if !userID.Equal(targetID) {
					t.Fatalf("expected target user id %q, got %q", targetID.Value(), userID.Value())
				}
				if !organizationID.Equal(executor.OrganizationID()) {
					t.Fatalf("expected organization id %q, got %q", executor.OrganizationID().Value(), organizationID.Value())
				}
				return nil, nil
			},
			update: func(context.Context, *adminmodel.User) error {
				t.Fatal("unexpected Update call")
				return nil
			},
		})

		err := useCase.Execute(context.Background(), UpdateUserActivationInput{
			ExecutorUserID: executor.ID(),
			UserID:         targetID,
			IsActive:       adminmodel.NewActiveStatus(false),
		})
		if !errors.Is(err, adminmodel.ErrManagedUserNotFound) {
			t.Fatalf("expected error %v, got %v", adminmodel.ErrManagedUserNotFound, err)
		}
	})
}

type updateUserActivationUserRepositoryStub struct {
	findByUserID                  func(ctx context.Context, userID adminmodel.UserID) (*adminmodel.User, error)
	findByUserIDAndOrganizationID func(ctx context.Context, userID adminmodel.UserID, organizationID adminmodel.OrganizationID) (*adminmodel.User, error)
	update                        func(ctx context.Context, user *adminmodel.User) error
}

func (s updateUserActivationUserRepositoryStub) FindByUserID(
	ctx context.Context,
	userID adminmodel.UserID,
) (*adminmodel.User, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func (s updateUserActivationUserRepositoryStub) FindByUserIDAndOrganizationID(
	ctx context.Context,
	userID adminmodel.UserID,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.User, error) {
	if s.findByUserIDAndOrganizationID == nil {
		return nil, nil
	}
	return s.findByUserIDAndOrganizationID(ctx, userID, organizationID)
}

func (s updateUserActivationUserRepositoryStub) Update(ctx context.Context, user *adminmodel.User) error {
	if s.update == nil {
		return nil
	}
	return s.update(ctx, user)
}

func newUpdateUserActivationAdminUser(
	t *testing.T,
	userID string,
	organizationID string,
	isSystemAdmin bool,
	isOrganizationAdmin bool,
) *adminmodel.User {
	t.Helper()

	id := mustNewUpdateUserActivationAdminUserID(t, userID)
	name, err := adminmodel.NewUserName("Meshica Taro")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	email, err := adminmodel.NewEmail(userID + "@example.com")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return adminmodel.NewUser(
		id,
		adminmodel.NewOrganizationID(organizationID),
		name,
		email,
		adminmodel.NewActiveStatus(true),
		adminmodel.NewSystemAdminStatus(isSystemAdmin),
		adminmodel.NewOrganizationAdminStatus(isOrganizationAdmin),
	)
}

func mustNewUpdateUserActivationAdminUserID(t *testing.T, value string) adminmodel.UserID {
	t.Helper()

	userID, err := adminmodel.NewUserID(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return userID
}
