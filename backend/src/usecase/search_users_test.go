package usecase

import (
	"context"
	"errors"
	"testing"

	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
)

func TestSearchUsersUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("allows system admin to search users by email across organizations", func(t *testing.T) {
		t.Parallel()

		executor := newSearchUsersAdminUser(t, "550e8400-e29b-41d4-a716-446655440005", "550e8400-e29b-41d4-a716-446655440105", true, false)
		profile := newSearchUsersAdminUserProfile(t, "550e8400-e29b-41d4-a716-446655440006", "550e8400-e29b-41d4-a716-446655440106")
		email, err := adminmodel.NewEmail("target@example.com")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		queryRepository := searchUsersUserProfileQueryRepositoryStub{
			findByEmail: func(_ context.Context, got adminmodel.Email) (*adminmodel.UserProfile, error) {
				if got.Value() != email.Value() {
					t.Fatalf("expected email %q, got %q", email.Value(), got.Value())
				}
				return profile, nil
			},
			findByEmailAndOrganizationID: func(context.Context, adminmodel.Email, adminmodel.OrganizationID) (*adminmodel.UserProfile, error) {
				t.Fatal("unexpected FindByEmailAndOrganizationID call")
				return nil, nil
			},
		}
		useCase := NewSearchUsersUseCase(
			searchUsersUserRepositoryStub{findByUserID: func(context.Context, adminmodel.UserID) (*adminmodel.User, error) {
				return executor, nil
			}},
			queryRepository,
		)

		got, err := useCase.Execute(context.Background(), SearchUsersInput{
			ExecutorUserID: executor.ID(),
			Email:          &email,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		if len(got) != 1 || got[0] != profile {
			t.Fatalf("expected profile %#v, got %#v", profile, got)
		}
	})

	t.Run("allows organization admin to search users in own organization", func(t *testing.T) {
		t.Parallel()

		executor := newSearchUsersAdminUser(t, "550e8400-e29b-41d4-a716-446655440007", "550e8400-e29b-41d4-a716-446655440107", false, true)
		profile := newSearchUsersAdminUserProfile(t, "550e8400-e29b-41d4-a716-446655440008", executor.OrganizationID().Value())
		name, err := adminmodel.NewUserName("Target User")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		queryRepository := searchUsersUserProfileQueryRepositoryStub{
			searchByName: func(context.Context, adminmodel.UserName) ([]*adminmodel.UserProfile, error) {
				t.Fatal("unexpected SearchByName call")
				return nil, nil
			},
			searchByNameAndOrganizationID: func(_ context.Context, got adminmodel.UserName, organizationID adminmodel.OrganizationID) ([]*adminmodel.UserProfile, error) {
				if got.Value() != name.Value() {
					t.Fatalf("expected name %q, got %q", name.Value(), got.Value())
				}
				if !organizationID.Equal(executor.OrganizationID()) {
					t.Fatalf("expected organization id %q, got %q", executor.OrganizationID().Value(), organizationID.Value())
				}
				return []*adminmodel.UserProfile{profile}, nil
			},
		}
		useCase := NewSearchUsersUseCase(
			searchUsersUserRepositoryStub{findByUserID: func(context.Context, adminmodel.UserID) (*adminmodel.User, error) {
				return executor, nil
			}},
			queryRepository,
		)

		got, err := useCase.Execute(context.Background(), SearchUsersInput{
			ExecutorUserID: executor.ID(),
			Name:           &name,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		if len(got) != 1 || got[0] != profile {
			t.Fatalf("expected profile %#v, got %#v", profile, got)
		}
	})

	t.Run("returns empty result when single-result search has no match", func(t *testing.T) {
		t.Parallel()

		executor := newSearchUsersAdminUser(t, "550e8400-e29b-41d4-a716-446655440009", "550e8400-e29b-41d4-a716-446655440109", true, false)
		userID := mustNewSearchUsersAdminUserID(t, "550e8400-e29b-41d4-a716-446655440010")
		useCase := NewSearchUsersUseCase(
			searchUsersUserRepositoryStub{findByUserID: func(context.Context, adminmodel.UserID) (*adminmodel.User, error) {
				return executor, nil
			}},
			searchUsersUserProfileQueryRepositoryStub{
				findByUserID: func(context.Context, adminmodel.UserID) (*adminmodel.UserProfile, error) {
					return nil, nil
				},
			},
		)

		got, err := useCase.Execute(context.Background(), SearchUsersInput{
			ExecutorUserID: executor.ID(),
			UserID:         &userID,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		if len(got) != 0 {
			t.Fatalf("expected empty result, got %#v", got)
		}
	})

	t.Run("returns error when search criteria is missing", func(t *testing.T) {
		t.Parallel()

		executorID := mustNewSearchUsersAdminUserID(t, "550e8400-e29b-41d4-a716-446655440011")
		useCase := NewSearchUsersUseCase(searchUsersUserRepositoryStub{}, searchUsersUserProfileQueryRepositoryStub{})

		_, err := useCase.Execute(context.Background(), SearchUsersInput{ExecutorUserID: executorID})
		if !errors.Is(err, adminmodel.ErrUserSearchCriteriaRequired) {
			t.Fatalf("expected error %v, got %v", adminmodel.ErrUserSearchCriteriaRequired, err)
		}
	})
}

type searchUsersUserRepositoryStub struct {
	findByUserID                  func(ctx context.Context, userID adminmodel.UserID) (*adminmodel.User, error)
	findByUserIDAndOrganizationID func(ctx context.Context, userID adminmodel.UserID, organizationID adminmodel.OrganizationID) (*adminmodel.User, error)
	update                        func(ctx context.Context, user *adminmodel.User) error
}

func (s searchUsersUserRepositoryStub) FindByUserID(ctx context.Context, userID adminmodel.UserID) (*adminmodel.User, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func (s searchUsersUserRepositoryStub) FindByUserIDAndOrganizationID(
	ctx context.Context,
	userID adminmodel.UserID,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.User, error) {
	if s.findByUserIDAndOrganizationID == nil {
		return nil, nil
	}
	return s.findByUserIDAndOrganizationID(ctx, userID, organizationID)
}

func (s searchUsersUserRepositoryStub) Update(ctx context.Context, user *adminmodel.User) error {
	if s.update == nil {
		return nil
	}
	return s.update(ctx, user)
}

type searchUsersUserProfileQueryRepositoryStub struct {
	list                          func(ctx context.Context) ([]*adminmodel.UserProfile, error)
	listByOrganizationID          func(ctx context.Context, organizationID adminmodel.OrganizationID) ([]*adminmodel.UserProfile, error)
	findByUserID                  func(ctx context.Context, userID adminmodel.UserID) (*adminmodel.UserProfile, error)
	findByUserIDAndOrganizationID func(ctx context.Context, userID adminmodel.UserID, organizationID adminmodel.OrganizationID) (*adminmodel.UserProfile, error)
	findByEmail                   func(ctx context.Context, email adminmodel.Email) (*adminmodel.UserProfile, error)
	findByEmailAndOrganizationID  func(ctx context.Context, email adminmodel.Email, organizationID adminmodel.OrganizationID) (*adminmodel.UserProfile, error)
	searchByName                  func(ctx context.Context, name adminmodel.UserName) ([]*adminmodel.UserProfile, error)
	searchByNameAndOrganizationID func(ctx context.Context, name adminmodel.UserName, organizationID adminmodel.OrganizationID) ([]*adminmodel.UserProfile, error)
}

func (s searchUsersUserProfileQueryRepositoryStub) List(ctx context.Context) ([]*adminmodel.UserProfile, error) {
	if s.list == nil {
		return nil, nil
	}
	return s.list(ctx)
}

func (s searchUsersUserProfileQueryRepositoryStub) ListByOrganizationID(
	ctx context.Context,
	organizationID adminmodel.OrganizationID,
) ([]*adminmodel.UserProfile, error) {
	if s.listByOrganizationID == nil {
		return nil, nil
	}
	return s.listByOrganizationID(ctx, organizationID)
}

func (s searchUsersUserProfileQueryRepositoryStub) FindByUserID(
	ctx context.Context,
	userID adminmodel.UserID,
) (*adminmodel.UserProfile, error) {
	if s.findByUserID == nil {
		return nil, nil
	}
	return s.findByUserID(ctx, userID)
}

func (s searchUsersUserProfileQueryRepositoryStub) FindByUserIDAndOrganizationID(
	ctx context.Context,
	userID adminmodel.UserID,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.UserProfile, error) {
	if s.findByUserIDAndOrganizationID == nil {
		return nil, nil
	}
	return s.findByUserIDAndOrganizationID(ctx, userID, organizationID)
}

func (s searchUsersUserProfileQueryRepositoryStub) FindByEmail(
	ctx context.Context,
	email adminmodel.Email,
) (*adminmodel.UserProfile, error) {
	if s.findByEmail == nil {
		return nil, nil
	}
	return s.findByEmail(ctx, email)
}

func (s searchUsersUserProfileQueryRepositoryStub) FindByEmailAndOrganizationID(
	ctx context.Context,
	email adminmodel.Email,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.UserProfile, error) {
	if s.findByEmailAndOrganizationID == nil {
		return nil, nil
	}
	return s.findByEmailAndOrganizationID(ctx, email, organizationID)
}

func (s searchUsersUserProfileQueryRepositoryStub) SearchByName(
	ctx context.Context,
	name adminmodel.UserName,
) ([]*adminmodel.UserProfile, error) {
	if s.searchByName == nil {
		return nil, nil
	}
	return s.searchByName(ctx, name)
}

func (s searchUsersUserProfileQueryRepositoryStub) SearchByNameAndOrganizationID(
	ctx context.Context,
	name adminmodel.UserName,
	organizationID adminmodel.OrganizationID,
) ([]*adminmodel.UserProfile, error) {
	if s.searchByNameAndOrganizationID == nil {
		return nil, nil
	}
	return s.searchByNameAndOrganizationID(ctx, name, organizationID)
}

func newSearchUsersAdminUser(
	t *testing.T,
	userID string,
	organizationID string,
	isSystemAdmin bool,
	isOrganizationAdmin bool,
) *adminmodel.User {
	t.Helper()

	id := mustNewSearchUsersAdminUserID(t, userID)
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

func newSearchUsersAdminUserProfile(t *testing.T, userID string, organizationID string) *adminmodel.UserProfile {
	t.Helper()

	return &adminmodel.UserProfile{
		User:         newSearchUsersAdminUser(t, userID, organizationID, false, false),
		Organization: newSearchUsersAdminOrganization(t, organizationID),
	}
}

func newSearchUsersAdminOrganization(t *testing.T, organizationID string) *adminmodel.Organization {
	t.Helper()

	name, err := adminmodel.NewOrganizationName("新卒研修")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return adminmodel.NewOrganization(adminmodel.NewOrganizationID(organizationID), name)
}

func mustNewSearchUsersAdminUserID(t *testing.T, value string) adminmodel.UserID {
	t.Helper()

	userID, err := adminmodel.NewUserID(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return userID
}
