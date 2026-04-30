package usecase

import (
	"context"
	"errors"
	"testing"

	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
)

func TestListUsersUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("allows system admin to list all users", func(t *testing.T) {
		t.Parallel()

		executor := newListUsersAdminUser(t, "550e8400-e29b-41d4-a716-446655440001", "550e8400-e29b-41d4-a716-446655440101", true, false)
		profile := newListUsersAdminUserProfile(t, "550e8400-e29b-41d4-a716-446655440002", "550e8400-e29b-41d4-a716-446655440102")
		queryRepository := listUsersUserProfileQueryRepositoryStub{
			list: func(context.Context) ([]*adminmodel.UserProfile, error) {
				return []*adminmodel.UserProfile{profile}, nil
			},
			listByOrganizationID: func(context.Context, adminmodel.OrganizationID) ([]*adminmodel.UserProfile, error) {
				t.Fatal("unexpected ListByOrganizationID call")
				return nil, nil
			},
		}
		useCase := NewListUsersUseCase(
			listUsersUserRepositoryStub{findByUserID: func(context.Context, adminmodel.UserID) (*adminmodel.User, error) {
				return executor, nil
			}},
			queryRepository,
		)

		got, err := useCase.Execute(context.Background(), ListUsersInput{ExecutorUserID: executor.ID()})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		if len(got) != 1 || got[0] != profile {
			t.Fatalf("expected profile %#v, got %#v", profile, got)
		}
	})

	t.Run("allows organization admin to list users in own organization", func(t *testing.T) {
		t.Parallel()

		executor := newListUsersAdminUser(t, "550e8400-e29b-41d4-a716-446655440003", "550e8400-e29b-41d4-a716-446655440103", false, true)
		profile := newListUsersAdminUserProfile(t, "550e8400-e29b-41d4-a716-446655440004", executor.OrganizationID().Value())
		queryRepository := listUsersUserProfileQueryRepositoryStub{
			list: func(context.Context) ([]*adminmodel.UserProfile, error) {
				t.Fatal("unexpected List call")
				return nil, nil
			},
			listByOrganizationID: func(_ context.Context, organizationID adminmodel.OrganizationID) ([]*adminmodel.UserProfile, error) {
				if !organizationID.Equal(executor.OrganizationID()) {
					t.Fatalf("expected organization id %q, got %q", executor.OrganizationID().Value(), organizationID.Value())
				}
				return []*adminmodel.UserProfile{profile}, nil
			},
		}
		useCase := NewListUsersUseCase(
			listUsersUserRepositoryStub{findByUserID: func(context.Context, adminmodel.UserID) (*adminmodel.User, error) {
				return executor, nil
			}},
			queryRepository,
		)

		got, err := useCase.Execute(context.Background(), ListUsersInput{ExecutorUserID: executor.ID()})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		if len(got) != 1 || got[0] != profile {
			t.Fatalf("expected profile %#v, got %#v", profile, got)
		}
	})

	t.Run("returns permission denied when active user is not admin", func(t *testing.T) {
		t.Parallel()

		executor := newListUsersAdminUser(t, "550e8400-e29b-41d4-a716-446655440005", "550e8400-e29b-41d4-a716-446655440105", false, false)
		queryRepository := listUsersUserProfileQueryRepositoryStub{
			list: func(context.Context) ([]*adminmodel.UserProfile, error) {
				t.Fatal("unexpected List call")
				return nil, nil
			},
			listByOrganizationID: func(context.Context, adminmodel.OrganizationID) ([]*adminmodel.UserProfile, error) {
				t.Fatal("unexpected ListByOrganizationID call")
				return nil, nil
			},
		}
		useCase := NewListUsersUseCase(
			listUsersUserRepositoryStub{findByUserID: func(context.Context, adminmodel.UserID) (*adminmodel.User, error) {
				return executor, nil
			}},
			queryRepository,
		)

		_, err := useCase.Execute(context.Background(), ListUsersInput{ExecutorUserID: executor.ID()})
		if !errors.Is(err, adminmodel.ErrAdminPermissionDenied) {
			t.Fatalf("expected error %v, got %v", adminmodel.ErrAdminPermissionDenied, err)
		}
	})
}

type listUsersUserRepositoryStub struct {
	findByUserID                  func(ctx context.Context, userID adminmodel.UserID) (*adminmodel.User, error)
	findByUserIDAndOrganizationID func(ctx context.Context, userID adminmodel.UserID, organizationID adminmodel.OrganizationID) (*adminmodel.User, error)
	update                        func(ctx context.Context, user *adminmodel.User) error
}

func (s listUsersUserRepositoryStub) FindByUserID(ctx context.Context, userID adminmodel.UserID) (*adminmodel.User, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func (s listUsersUserRepositoryStub) FindByUserIDAndOrganizationID(
	ctx context.Context,
	userID adminmodel.UserID,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.User, error) {
	if s.findByUserIDAndOrganizationID == nil {
		return nil, nil
	}
	return s.findByUserIDAndOrganizationID(ctx, userID, organizationID)
}

func (s listUsersUserRepositoryStub) Update(ctx context.Context, user *adminmodel.User) error {
	if s.update == nil {
		return nil
	}
	return s.update(ctx, user)
}

type listUsersUserProfileQueryRepositoryStub struct {
	list                          func(ctx context.Context) ([]*adminmodel.UserProfile, error)
	listByOrganizationID          func(ctx context.Context, organizationID adminmodel.OrganizationID) ([]*adminmodel.UserProfile, error)
	findByUserID                  func(ctx context.Context, userID adminmodel.UserID) (*adminmodel.UserProfile, error)
	findByUserIDAndOrganizationID func(ctx context.Context, userID adminmodel.UserID, organizationID adminmodel.OrganizationID) (*adminmodel.UserProfile, error)
	findByEmail                   func(ctx context.Context, email adminmodel.Email) (*adminmodel.UserProfile, error)
	findByEmailAndOrganizationID  func(ctx context.Context, email adminmodel.Email, organizationID adminmodel.OrganizationID) (*adminmodel.UserProfile, error)
	searchByName                  func(ctx context.Context, name adminmodel.UserName) ([]*adminmodel.UserProfile, error)
	searchByNameAndOrganizationID func(ctx context.Context, name adminmodel.UserName, organizationID adminmodel.OrganizationID) ([]*adminmodel.UserProfile, error)
}

func (s listUsersUserProfileQueryRepositoryStub) List(ctx context.Context) ([]*adminmodel.UserProfile, error) {
	if s.list == nil {
		return nil, nil
	}
	return s.list(ctx)
}

func (s listUsersUserProfileQueryRepositoryStub) ListByOrganizationID(
	ctx context.Context,
	organizationID adminmodel.OrganizationID,
) ([]*adminmodel.UserProfile, error) {
	if s.listByOrganizationID == nil {
		return nil, nil
	}
	return s.listByOrganizationID(ctx, organizationID)
}

func (s listUsersUserProfileQueryRepositoryStub) FindByUserID(
	ctx context.Context,
	userID adminmodel.UserID,
) (*adminmodel.UserProfile, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func (s listUsersUserProfileQueryRepositoryStub) FindByUserIDAndOrganizationID(
	ctx context.Context,
	userID adminmodel.UserID,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.UserProfile, error) {
	if s.findByUserIDAndOrganizationID == nil {
		return nil, nil
	}
	return s.findByUserIDAndOrganizationID(ctx, userID, organizationID)
}

func (s listUsersUserProfileQueryRepositoryStub) FindByEmail(
	ctx context.Context,
	email adminmodel.Email,
) (*adminmodel.UserProfile, error) {
	if s.findByEmail == nil {
		return nil, nil
	}
	return s.findByEmail(ctx, email)
}

func (s listUsersUserProfileQueryRepositoryStub) FindByEmailAndOrganizationID(
	ctx context.Context,
	email adminmodel.Email,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.UserProfile, error) {
	if s.findByEmailAndOrganizationID == nil {
		return nil, nil
	}
	return s.findByEmailAndOrganizationID(ctx, email, organizationID)
}

func (s listUsersUserProfileQueryRepositoryStub) SearchByName(
	ctx context.Context,
	name adminmodel.UserName,
) ([]*adminmodel.UserProfile, error) {
	if s.searchByName == nil {
		return nil, nil
	}
	return s.searchByName(ctx, name)
}

func (s listUsersUserProfileQueryRepositoryStub) SearchByNameAndOrganizationID(
	ctx context.Context,
	name adminmodel.UserName,
	organizationID adminmodel.OrganizationID,
) ([]*adminmodel.UserProfile, error) {
	if s.searchByNameAndOrganizationID == nil {
		return nil, nil
	}
	return s.searchByNameAndOrganizationID(ctx, name, organizationID)
}

func newListUsersAdminUser(
	t *testing.T,
	userID string,
	organizationID string,
	isSystemAdmin bool,
	isOrganizationAdmin bool,
) *adminmodel.User {
	t.Helper()

	id := mustNewListUsersAdminUserID(t, userID)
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

func newListUsersAdminUserProfile(t *testing.T, userID string, organizationID string) *adminmodel.UserProfile {
	t.Helper()

	return &adminmodel.UserProfile{
		User:         newListUsersAdminUser(t, userID, organizationID, false, false),
		Organization: newListUsersAdminOrganization(t, organizationID),
	}
}

func newListUsersAdminOrganization(t *testing.T, organizationID string) *adminmodel.Organization {
	t.Helper()

	name, err := adminmodel.NewOrganizationName("新卒研修")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return adminmodel.NewOrganization(adminmodel.NewOrganizationID(organizationID), name)
}

func mustNewListUsersAdminUserID(t *testing.T, value string) adminmodel.UserID {
	t.Helper()

	userID, err := adminmodel.NewUserID(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return userID
}
