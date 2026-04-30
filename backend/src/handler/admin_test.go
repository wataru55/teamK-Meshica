package handler

import (
	"context"
	"errors"
	"net/http"
	"testing"

	"connectrpc.com/connect"
	adminv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/admin/v1"
	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

func TestAdminHandlerListUsers(t *testing.T) {
	t.Parallel()

	t.Run("returns users", func(t *testing.T) {
		t.Parallel()

		handler := newTestAdminHandler(
			adminListUsersUseCaseStub{
				execute: func(_ context.Context, input usecase.ListUsersInput) ([]*adminmodel.UserProfile, error) {
					if input.ExecutorUserID.Value() != "executor-1" {
						t.Fatalf("expected executor user id %q, got %q", "executor-1", input.ExecutorUserID.Value())
					}

					return []*adminmodel.UserProfile{
						newAdminUserProfileForTest(
							t,
							"user-1",
							"org-1",
							"Meshica Taro",
							"taro@example.com",
							"新卒研修",
							true,
						),
					}, nil
				},
			},
			adminSearchUsersUseCaseStub{},
			adminUpdateUserActivationUseCaseStub{},
			adminAuthenticatedUserResolverStub{
				resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
					return newAdminCommunityUserIDForTest(t, "executor-1"), nil
				},
			},
		)

		res, err := handler.ListUsers(context.Background(), connect.NewRequest(&adminv1.ListUsersRequest{}))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		users := res.Msg.GetUsers()
		if len(users) != 1 {
			t.Fatalf("expected 1 user, got %d", len(users))
		}
		if users[0].GetId() != "user-1" {
			t.Fatalf("expected user id %q, got %q", "user-1", users[0].GetId())
		}
		if users[0].GetName() != "Meshica Taro" {
			t.Fatalf("expected user name %q, got %q", "Meshica Taro", users[0].GetName())
		}
		if users[0].GetEmail() != "taro@example.com" {
			t.Fatalf("expected email %q, got %q", "taro@example.com", users[0].GetEmail())
		}
		if users[0].GetOrganization().GetOrganizationId() != "org-1" {
			t.Fatalf("expected organization id %q, got %q", "org-1", users[0].GetOrganization().GetOrganizationId())
		}
		if users[0].GetOrganization().GetName() != "新卒研修" {
			t.Fatalf("expected organization name %q, got %q", "新卒研修", users[0].GetOrganization().GetName())
		}
		if !users[0].GetIsActive() {
			t.Fatal("expected user to be active")
		}
	})

	t.Run("returns unauthenticated when resolver fails", func(t *testing.T) {
		t.Parallel()

		handler := newTestAdminHandler(
			adminListUsersUseCaseStub{
				execute: func(_ context.Context, _ usecase.ListUsersInput) ([]*adminmodel.UserProfile, error) {
					t.Fatal("usecase should not be called when resolver fails")
					return nil, nil
				},
			},
			adminSearchUsersUseCaseStub{},
			adminUpdateUserActivationUseCaseStub{},
			adminAuthenticatedUserResolverStub{
				resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
					return communitymodel.UserID{}, errors.New("resolver failed")
				},
			},
		)

		_, err := handler.ListUsers(context.Background(), connect.NewRequest(&adminv1.ListUsersRequest{}))
		assertAdminConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})

	t.Run("returns permission denied from usecase", func(t *testing.T) {
		t.Parallel()

		handler := newTestAdminHandler(
			adminListUsersUseCaseStub{
				execute: func(_ context.Context, _ usecase.ListUsersInput) ([]*adminmodel.UserProfile, error) {
					return nil, adminmodel.ErrAdminPermissionDenied
				},
			},
			adminSearchUsersUseCaseStub{},
			adminUpdateUserActivationUseCaseStub{},
			adminAuthenticatedUserResolverStub{
				resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
					return newAdminCommunityUserIDForTest(t, "executor-1"), nil
				},
			},
		)

		_, err := handler.ListUsers(context.Background(), connect.NewRequest(&adminv1.ListUsersRequest{}))
		assertAdminConnectErrorCode(t, err, connect.CodePermissionDenied)
	})
}

func TestAdminHandlerSearchUsers(t *testing.T) {
	t.Parallel()

	t.Run("searches by email", func(t *testing.T) {
		t.Parallel()

		handler := newTestAdminHandler(
			adminListUsersUseCaseStub{},
			adminSearchUsersUseCaseStub{
				execute: func(_ context.Context, input usecase.SearchUsersInput) ([]*adminmodel.UserProfile, error) {
					if input.ExecutorUserID.Value() != "executor-1" {
						t.Fatalf("expected executor user id %q, got %q", "executor-1", input.ExecutorUserID.Value())
					}
					if input.Email == nil || input.Email.Value() != "target@example.com" {
						t.Fatalf("unexpected email: %+v", input.Email)
					}
					if input.UserID != nil {
						t.Fatalf("expected user id to be nil, got %+v", input.UserID)
					}
					if input.Name != nil {
						t.Fatalf("expected name to be nil, got %+v", input.Name)
					}

					return []*adminmodel.UserProfile{
						newAdminUserProfileForTest(
							t,
							"user-1",
							"org-1",
							"Meshica Taro",
							"target@example.com",
							"新卒研修",
							true,
						),
					}, nil
				},
			},
			adminUpdateUserActivationUseCaseStub{},
			adminAuthenticatedUserResolverStub{
				resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
					return newAdminCommunityUserIDForTest(t, "executor-1"), nil
				},
			},
		)

		req := connect.NewRequest(&adminv1.SearchUsersRequest{
			Search: &adminv1.SearchUsersRequest_Email{Email: "target@example.com"},
		})

		res, err := handler.SearchUsers(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		users := res.Msg.GetUsers()
		if len(users) != 1 {
			t.Fatalf("expected 1 user, got %d", len(users))
		}
		if users[0].GetEmail() != "target@example.com" {
			t.Fatalf("expected email %q, got %q", "target@example.com", users[0].GetEmail())
		}
	})

	t.Run("returns invalid argument when search criteria is missing", func(t *testing.T) {
		t.Parallel()

		handler := newTestAdminHandler(
			adminListUsersUseCaseStub{},
			adminSearchUsersUseCaseStub{
				execute: func(_ context.Context, _ usecase.SearchUsersInput) ([]*adminmodel.UserProfile, error) {
					t.Fatal("usecase should not be called when search criteria is missing")
					return nil, nil
				},
			},
			adminUpdateUserActivationUseCaseStub{},
			adminAuthenticatedUserResolverStub{
				resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
					return newAdminCommunityUserIDForTest(t, "executor-1"), nil
				},
			},
		)

		_, err := handler.SearchUsers(context.Background(), connect.NewRequest(&adminv1.SearchUsersRequest{}))
		assertAdminConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})
}

func TestAdminHandlerUpdateUserActivation(t *testing.T) {
	t.Parallel()

	t.Run("updates activation", func(t *testing.T) {
		t.Parallel()

		handler := newTestAdminHandler(
			adminListUsersUseCaseStub{},
			adminSearchUsersUseCaseStub{},
			adminUpdateUserActivationUseCaseStub{
				execute: func(_ context.Context, input usecase.UpdateUserActivationInput) error {
					if input.ExecutorUserID.Value() != "executor-1" {
						t.Fatalf("expected executor user id %q, got %q", "executor-1", input.ExecutorUserID.Value())
					}
					if input.UserID.Value() != "user-1" {
						t.Fatalf("expected target user id %q, got %q", "user-1", input.UserID.Value())
					}
					if input.IsActive.Value() {
						t.Fatal("expected target user to be inactive")
					}

					return nil
				},
			},
			adminAuthenticatedUserResolverStub{
				resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
					return newAdminCommunityUserIDForTest(t, "executor-1"), nil
				},
			},
		)

		req := connect.NewRequest(&adminv1.UpdateUserActivationRequest{
			UserId:   "user-1",
			IsActive: false,
		})

		if _, err := handler.UpdateUserActivation(context.Background(), req); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("returns invalid argument on empty user id", func(t *testing.T) {
		t.Parallel()

		handler := newTestAdminHandler(
			adminListUsersUseCaseStub{},
			adminSearchUsersUseCaseStub{},
			adminUpdateUserActivationUseCaseStub{
				execute: func(_ context.Context, _ usecase.UpdateUserActivationInput) error {
					t.Fatal("usecase should not be called when user id is invalid")
					return nil
				},
			},
			adminAuthenticatedUserResolverStub{
				resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
					return newAdminCommunityUserIDForTest(t, "executor-1"), nil
				},
			},
		)

		req := connect.NewRequest(&adminv1.UpdateUserActivationRequest{UserId: "   "})

		_, err := handler.UpdateUserActivation(context.Background(), req)
		assertAdminConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})

	t.Run("returns not found from usecase", func(t *testing.T) {
		t.Parallel()

		handler := newTestAdminHandler(
			adminListUsersUseCaseStub{},
			adminSearchUsersUseCaseStub{},
			adminUpdateUserActivationUseCaseStub{
				execute: func(_ context.Context, _ usecase.UpdateUserActivationInput) error {
					return adminmodel.ErrManagedUserNotFound
				},
			},
			adminAuthenticatedUserResolverStub{
				resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
					return newAdminCommunityUserIDForTest(t, "executor-1"), nil
				},
			},
		)

		req := connect.NewRequest(&adminv1.UpdateUserActivationRequest{
			UserId:   "user-404",
			IsActive: false,
		})

		_, err := handler.UpdateUserActivation(context.Background(), req)
		assertAdminConnectErrorCode(t, err, connect.CodeNotFound)
	})
}

type adminListUsersUseCaseStub struct {
	execute func(ctx context.Context, input usecase.ListUsersInput) ([]*adminmodel.UserProfile, error)
}

func (s adminListUsersUseCaseStub) Execute(
	ctx context.Context,
	input usecase.ListUsersInput,
) ([]*adminmodel.UserProfile, error) {
	if s.execute == nil {
		return nil, errors.New("list users usecase is not configured")
	}
	return s.execute(ctx, input)
}

type adminSearchUsersUseCaseStub struct {
	execute func(ctx context.Context, input usecase.SearchUsersInput) ([]*adminmodel.UserProfile, error)
}

func (s adminSearchUsersUseCaseStub) Execute(
	ctx context.Context,
	input usecase.SearchUsersInput,
) ([]*adminmodel.UserProfile, error) {
	if s.execute == nil {
		return nil, errors.New("search users usecase is not configured")
	}
	return s.execute(ctx, input)
}

type adminUpdateUserActivationUseCaseStub struct {
	execute func(ctx context.Context, input usecase.UpdateUserActivationInput) error
}

func (s adminUpdateUserActivationUseCaseStub) Execute(
	ctx context.Context,
	input usecase.UpdateUserActivationInput,
) error {
	if s.execute == nil {
		return errors.New("update user activation usecase is not configured")
	}
	return s.execute(ctx, input)
}

type adminAuthenticatedUserResolverStub struct {
	resolve func(ctx context.Context, header http.Header) (communitymodel.UserID, error)
}

func (s adminAuthenticatedUserResolverStub) Resolve(
	ctx context.Context,
	header http.Header,
) (communitymodel.UserID, error) {
	if s.resolve == nil {
		return communitymodel.UserID{}, nil
	}
	return s.resolve(ctx, header)
}

func newTestAdminHandler(
	listUsersUseCase usecase.ListUsersUseCase,
	searchUsersUseCase usecase.SearchUsersUseCase,
	updateUserActivationUseCase usecase.UpdateUserActivationUseCase,
	authenticatedUserResolver adminAuthenticatedUserResolverStub,
) *AdminHandler {
	return NewAdminHandler(
		listUsersUseCase,
		searchUsersUseCase,
		updateUserActivationUseCase,
		authenticatedUserResolver,
	)
}

func newAdminUserProfileForTest(
	t *testing.T,
	userID string,
	organizationID string,
	userName string,
	email string,
	organizationName string,
	isActive bool,
) *adminmodel.UserProfile {
	t.Helper()

	name, err := adminmodel.NewUserName(userName)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	domainEmail, err := adminmodel.NewEmail(email)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	domainOrganizationName, err := adminmodel.NewOrganizationName(organizationName)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return &adminmodel.UserProfile{
		User: adminmodel.NewUser(
			newAdminUserIDForTest(t, userID),
			adminmodel.NewOrganizationID(organizationID),
			name,
			domainEmail,
			adminmodel.NewActiveStatus(isActive),
			adminmodel.NewSystemAdminStatus(false),
			adminmodel.NewOrganizationAdminStatus(false),
		),
		Organization: adminmodel.NewOrganization(
			adminmodel.NewOrganizationID(organizationID),
			domainOrganizationName,
		),
	}
}

func newAdminUserIDForTest(t *testing.T, value string) adminmodel.UserID {
	t.Helper()

	id, err := adminmodel.NewUserID(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return id
}

func newAdminCommunityUserIDForTest(t *testing.T, value string) communitymodel.UserID {
	t.Helper()

	id, err := communitymodel.NewUserID(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return id
}

func assertAdminConnectErrorCode(t *testing.T, err error, want connect.Code) {
	t.Helper()

	if err == nil {
		t.Fatal("expected error, got nil")
	}

	var connectErr *connect.Error
	if !errors.As(err, &connectErr) {
		t.Fatalf("expected connect error, got %T", err)
	}

	if connectErr.Code() != want {
		t.Fatalf("expected code %v, got %v", want, connectErr.Code())
	}
}
