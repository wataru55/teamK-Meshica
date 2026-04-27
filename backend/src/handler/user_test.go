package handler

import (
	"context"
	"errors"
	"net/http"
	"testing"

	"connectrpc.com/connect"
	communityv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

func TestUserHandlerGetUserProfile(t *testing.T) {
	t.Parallel()

	t.Run("returns profile and marks login user", func(t *testing.T) {
		t.Parallel()

		profile := newTestUserProfile(t, "user-1", "org-1", "Meshica Taro", "/avatars/user-1.png", "新卒研修")
		handler := newTestUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, input usecase.GetUserProfileInput) (*communitymodel.UserProfile, error) {
				if input.LoginUserID.Value() != "user-1" {
					t.Fatalf("expected login user id %q, got %q", "user-1", input.LoginUserID.Value())
				}
				if input.UserID.Value() != "user-1" {
					t.Fatalf("expected user id %q, got %q", "user-1", input.UserID.Value())
				}
				return profile, nil
			},
		}, stubUpdateMyProfileUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
			return newCommunityUserIDForTest(t, "user-1"), nil
		}})

		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-1"})

		res, err := handler.GetUserProfile(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		if res.Msg.GetUser().GetUserId() != "user-1" {
			t.Fatalf("expected user id %q, got %q", "user-1", res.Msg.GetUser().GetUserId())
		}
		if res.Msg.GetUser().GetName() != "Meshica Taro" {
			t.Fatalf("expected name %q, got %q", "Meshica Taro", res.Msg.GetUser().GetName())
		}
		if res.Msg.GetUser().GetBio() != "よろしくお願いします" {
			t.Fatalf("expected bio %q, got %q", "よろしくお願いします", res.Msg.GetUser().GetBio())
		}
		if res.Msg.GetUser().GetAvatarUrl() != "https://example.jp/avatars/user-1.png" {
			t.Fatalf("expected avatar url %q, got %q", "https://example.jp/avatars/user-1.png", res.Msg.GetUser().GetAvatarUrl())
		}
		if res.Msg.GetUser().GetOrganization().GetId() != "org-1" {
			t.Fatalf("expected org id %q, got %q", "org-1", res.Msg.GetUser().GetOrganization().GetId())
		}
		if res.Msg.GetUser().GetOrganization().GetOrgName() != "新卒研修" {
			t.Fatalf("expected org name %q, got %q", "新卒研修", res.Msg.GetUser().GetOrganization().GetOrgName())
		}
		if !res.Msg.GetIsLoginUser() {
			t.Fatal("expected is_login_user to be true")
		}
	})

	t.Run("returns false when login user differs", func(t *testing.T) {
		t.Parallel()

		profile := newTestUserProfile(t, "user-2", "org-2", "Meshica Hanako", "/avatars/user-2.png", "メディア事業部")
		handler := newTestUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ usecase.GetUserProfileInput) (*communitymodel.UserProfile, error) {
				return profile, nil
			},
		}, stubUpdateMyProfileUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
			return newCommunityUserIDForTest(t, "user-1"), nil
		}})

		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-2"})

		res, err := handler.GetUserProfile(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if res.Msg.GetIsLoginUser() {
			t.Fatal("expected is_login_user to be false")
		}
	})

	t.Run("returns unauthenticated without authorization header", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ usecase.GetUserProfileInput) (*communitymodel.UserProfile, error) {
				t.Fatal("usecase should not be called when login user id is empty")
				return nil, nil
			},
		}, stubUpdateMyProfileUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
			return communitymodel.UserID{}, errors.New("login user id is required")
		}})

		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-1"})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})

	t.Run("returns invalid argument on empty user id", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(stubGetUserProfileUseCase{}, stubUpdateMyProfileUseCase{}, stubAuthenticatedUserResolver{})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "   "})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})

	t.Run("returns not found from usecase", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ usecase.GetUserProfileInput) (*communitymodel.UserProfile, error) {
				return nil, communitymodel.ErrUserProfileNotFound
			},
		}, stubUpdateMyProfileUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
			return newCommunityUserIDForTest(t, "user-1"), nil
		}})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-404"})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeNotFound)
	})

	t.Run("returns internal on unexpected usecase error", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ usecase.GetUserProfileInput) (*communitymodel.UserProfile, error) {
				return nil, errors.New("boom")
			},
		}, stubUpdateMyProfileUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
			return newCommunityUserIDForTest(t, "user-1"), nil
		}})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-1"})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeInternal)
	})

	t.Run("returns permission denied when usecase rejects cross organization access", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ usecase.GetUserProfileInput) (*communitymodel.UserProfile, error) {
				return nil, communitymodel.ErrUserProfileForbidden
			},
		}, stubUpdateMyProfileUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
			return newCommunityUserIDForTest(t, "user-1"), nil
		}})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-2"})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodePermissionDenied)
	})

	t.Run("returns unauthenticated on non bearer authorization", func(t *testing.T) {
		t.Parallel()

		profile := newTestUserProfile(t, "user-1", "org-1", "Meshica Taro", "/avatars/user-1.png", "新卒研修")
		handler := newTestUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ usecase.GetUserProfileInput) (*communitymodel.UserProfile, error) {
				return profile, nil
			},
		}, stubUpdateMyProfileUseCase{}, stubAuthenticatedUserResolver{
			resolve: func(_ context.Context, header http.Header) (communitymodel.UserID, error) {
				if header.Get("Authorization") == "Basic abc" {
					return communitymodel.UserID{}, errors.New("authorization header must use bearer token")
				}
				return communitymodel.UserID{}, nil
			},
		})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-1"})
		req.Header().Set("Authorization", "Basic abc")

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})

	t.Run("returns unauthenticated when resolver fails", func(t *testing.T) {
		t.Parallel()

		profile := newTestUserProfile(t, "user-1", "org-1", "Meshica Taro", "/avatars/user-1.png", "新卒研修")
		handler := newTestUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ usecase.GetUserProfileInput) (*communitymodel.UserProfile, error) {
				return profile, nil
			},
		}, stubUpdateMyProfileUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
			return communitymodel.UserID{}, errors.New("resolver failed")
		}})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-1"})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})
}

func TestUserHandlerUpdateMyProfile(t *testing.T) {
	t.Parallel()

	t.Run("updates login user profile", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{
				execute: func(_ context.Context, input usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
					if input.UserID.Value() != "user-1" {
						t.Fatalf("expected user id %q, got %q", "user-1", input.UserID.Value())
					}
					if input.Name == nil || input.Name.Value() != "Updated Name" {
						t.Fatalf("unexpected name: %+v", input.Name)
					}
					if input.Bio == nil || input.Bio.Value() != "updated bio" {
						t.Fatalf("unexpected bio: %+v", input.Bio)
					}
					profile := newTestUserProfile(t, "user-1", "org-1", "Updated Name", "/avatars/user-1.png", "新卒研修")
					updatedBio, err := communitymodel.NewUserBio("updated bio")
					if err != nil {
						t.Fatalf("unexpected error: %v", err)
					}
					if err := profile.User.UpdateProfile(nil, &updatedBio, nil); err != nil {
						t.Fatalf("unexpected error: %v", err)
					}
					return profile, nil
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		name := "Updated Name"
		bio := "updated bio"
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{Name: &name, Bio: &bio})

		res, err := handler.UpdateMyProfile(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got := res.Msg.GetUser().GetUserId(); got != "user-1" {
			t.Fatalf("expected user id %q, got %q", "user-1", got)
		}
		if got := res.Msg.GetUser().GetName(); got != "Updated Name" {
			t.Fatalf("expected name %q, got %q", "Updated Name", got)
		}
		if got := res.Msg.GetUser().GetBio(); got != "updated bio" {
			t.Fatalf("expected bio %q, got %q", "updated bio", got)
		}
	})

	t.Run("returns invalid argument when name is invalid", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		name := ""
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{Name: &name})

		_, err := handler.UpdateMyProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})

	t.Run("returns unauthenticated when resolver fails", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return communitymodel.UserID{}, errors.New("resolver failed")
			}},
		)
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{})

		_, err := handler.UpdateMyProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})

	t.Run("returns not found from usecase", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{
				execute: func(_ context.Context, _ usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
					return nil, communitymodel.ErrUserNotFound
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-404"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{})

		_, err := handler.UpdateMyProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeNotFound)
	})

	t.Run("returns failed precondition for inactive user", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{
				execute: func(_ context.Context, _ usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
					return nil, communitymodel.ErrInactiveUserProfileUpdate
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{})

		_, err := handler.UpdateMyProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeFailedPrecondition)
	})

	t.Run("passes nil tag ids when not provided", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{
				execute: func(_ context.Context, input usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
					if input.TagIDs != nil {
						t.Fatal("expected tag ids to be nil")
					}
					return newTestUserProfile(t, "user-1", "org-1", "Name", "/avatars/user-1.png", "新卒研修"), nil
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{})

		if _, err := handler.UpdateMyProfile(context.Background(), req); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("passes empty slice when empty TagIdList is provided", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{
				execute: func(_ context.Context, input usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
					if input.TagIDs == nil {
						t.Fatal("expected tag ids to be non-nil")
					}
					if len(*input.TagIDs) != 0 {
						t.Fatalf("expected empty tag ids, got %d", len(*input.TagIDs))
					}
					return newTestUserProfile(t, "user-1", "org-1", "Name", "/avatars/user-1.png", "新卒研修"), nil
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{
			TagIds: &communityv1.TagIdList{TagIds: []string{}},
		})

		if _, err := handler.UpdateMyProfile(context.Background(), req); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("converts tag ids and forwards to usecase", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{
				execute: func(_ context.Context, input usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
					if input.TagIDs == nil || len(*input.TagIDs) != 2 {
						t.Fatalf("expected 2 tag ids, got %+v", input.TagIDs)
					}
					if (*input.TagIDs)[0].Value() != "tag-1" {
						t.Fatalf("unexpected first tag id: %s", (*input.TagIDs)[0].Value())
					}
					return newTestUserProfile(t, "user-1", "org-1", "Name", "/avatars/user-1.png", "新卒研修"), nil
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{
			TagIds: &communityv1.TagIdList{TagIds: []string{"tag-1", "tag-2"}},
		})

		if _, err := handler.UpdateMyProfile(context.Background(), req); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("returns invalid argument when tag id is empty string", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{
			TagIds: &communityv1.TagIdList{TagIds: []string{""}},
		})

		_, err := handler.UpdateMyProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})

	t.Run("maps tag domain errors to invalid argument", func(t *testing.T) {
		t.Parallel()

		cases := []struct {
			name string
			err  error
		}{
			{name: "tag not found", err: communitymodel.ErrTagNotFound},
			{name: "too many tags", err: communitymodel.ErrTooManyUserTags},
			{name: "duplicate", err: communitymodel.ErrDuplicateUserTag},
		}

		for _, tc := range cases {
			tc := tc
			t.Run(tc.name, func(t *testing.T) {
				t.Parallel()

				handler := newTestUserHandler(
					stubGetUserProfileUseCase{},
					stubUpdateMyProfileUseCase{
						execute: func(_ context.Context, _ usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
							return nil, tc.err
						},
					},
					stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
						return newCommunityUserIDForTest(t, "user-1"), nil
					}},
				)
				req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{})

				_, err := handler.UpdateMyProfile(context.Background(), req)
				assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
			})
		}
	})

	t.Run("maps inactive user tag update to failed precondition", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{
				execute: func(_ context.Context, _ usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
					return nil, communitymodel.ErrInactiveUserTagUpdate
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{})

		_, err := handler.UpdateMyProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeFailedPrecondition)
	})
}

type stubGetUserProfileUseCase struct {
	execute func(ctx context.Context, input usecase.GetUserProfileInput) (*communitymodel.UserProfile, error)
}

func (s stubGetUserProfileUseCase) Execute(ctx context.Context, input usecase.GetUserProfileInput) (*communitymodel.UserProfile, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, input)
}

type stubUpdateMyProfileUseCase struct {
	execute func(ctx context.Context, input usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error)
}

func (s stubUpdateMyProfileUseCase) Execute(ctx context.Context, input usecase.UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, input)
}

func newTestUserHandler(
	getUserProfileUseCase usecase.GetUserProfileUseCase,
	updateMyProfileUseCase usecase.UpdateMyProfileUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
) *UserHandler {
	return NewUserHandler(
		getUserProfileUseCase,
		updateMyProfileUseCase,
		authenticatedUserResolver,
		NewAvatarURLBuilder("https://example.jp"),
	)
}

func assertConnectErrorCode(t *testing.T, err error, want connect.Code) {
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

func newTestUserProfile(t *testing.T, userID, orgID, userName, avatarPath, orgName string) *communitymodel.UserProfile {
	t.Helper()

	name, err := communitymodel.NewUserName(userName)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	email, err := communitymodel.NewEmail("test@example.com")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	bio, err := communitymodel.NewUserBio("よろしくお願いします")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	orgDisplayName, err := communitymodel.NewOrganizationName(orgName)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	var domainAvatarPath communitymodel.AvatarPath
	var domainAvatarPathRef *communitymodel.AvatarPath
	if avatarPath != "" {
		domainAvatarPath, err = communitymodel.NewAvatarPath(avatarPath)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		domainAvatarPathRef = &domainAvatarPath
	}

	userBioRef := &bio

	return &communitymodel.UserProfile{
		User: communitymodel.NewUser(
			newCommunityUserIDForTest(t, userID),
			communitymodel.NewOrganizationID(orgID),
			name,
			email,
			domainAvatarPathRef,
			communitymodel.NewActiveStatus(true),
			userBioRef,
		),
		Organization: communitymodel.NewOrganization(
			communitymodel.NewOrganizationID(orgID),
			orgDisplayName,
		),
	}
}

func newCommunityUserIDForTest(t *testing.T, value string) communitymodel.UserID {
	t.Helper()

	id, err := communitymodel.NewUserID(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return id
}

type stubAuthenticatedUserResolver struct {
	resolve func(ctx context.Context, header http.Header) (communitymodel.UserID, error)
}

func (s stubAuthenticatedUserResolver) Resolve(ctx context.Context, header http.Header) (communitymodel.UserID, error) {
	if s.resolve == nil {
		return communitymodel.UserID{}, nil
	}
	return s.resolve(ctx, header)
}
