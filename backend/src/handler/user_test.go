package handler

import (
	"context"
	"errors"
	"net/http"
	"testing"
	"time"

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
		}, stubUpdateMyProfileUseCase{}, stubCreateMyAvatarUploadUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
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
		}, stubUpdateMyProfileUseCase{}, stubCreateMyAvatarUploadUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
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
		}, stubUpdateMyProfileUseCase{}, stubCreateMyAvatarUploadUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
			return communitymodel.UserID{}, errors.New("login user id is required")
		}})

		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-1"})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})

	t.Run("returns invalid argument on empty user id", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(stubGetUserProfileUseCase{}, stubUpdateMyProfileUseCase{}, stubCreateMyAvatarUploadUseCase{}, stubAuthenticatedUserResolver{})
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
		}, stubUpdateMyProfileUseCase{}, stubCreateMyAvatarUploadUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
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
		}, stubUpdateMyProfileUseCase{}, stubCreateMyAvatarUploadUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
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
		}, stubUpdateMyProfileUseCase{}, stubCreateMyAvatarUploadUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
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
		}, stubUpdateMyProfileUseCase{}, stubCreateMyAvatarUploadUseCase{}, stubAuthenticatedUserResolver{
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
		}, stubUpdateMyProfileUseCase{}, stubCreateMyAvatarUploadUseCase{}, stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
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
			stubCreateMyAvatarUploadUseCase{},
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
			stubCreateMyAvatarUploadUseCase{},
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
			stubCreateMyAvatarUploadUseCase{},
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
			stubCreateMyAvatarUploadUseCase{},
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
			stubCreateMyAvatarUploadUseCase{},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{})

		_, err := handler.UpdateMyProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeFailedPrecondition)
	})
}

func TestUserHandlerCreateMyAvatarUpload(t *testing.T) {
	t.Parallel()

	t.Run("returns presigned post fields", func(t *testing.T) {
		t.Parallel()

		expiresAt := time.Date(2026, 4, 27, 10, 5, 0, 0, time.UTC)
		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{},
			stubCreateMyAvatarUploadUseCase{
				execute: func(_ context.Context, input usecase.CreateMyAvatarUploadInput) (*usecase.CreateMyAvatarUploadOutput, error) {
					if input.UserID.Value() != "user-1" {
						t.Fatalf("expected user id %q, got %q", "user-1", input.UserID.Value())
					}
					if input.Filename != "avatar.png" {
						t.Fatalf("expected filename %q, got %q", "avatar.png", input.Filename)
					}
					if input.ContentType != "image/png" {
						t.Fatalf("expected content type %q, got %q", "image/png", input.ContentType)
					}
					if input.SizeBytes != 1234 {
						t.Fatalf("expected size %d, got %d", 1234, input.SizeBytes)
					}
					return &usecase.CreateMyAvatarUploadOutput{
						PresignedPostURL:   "https://bucket.s3.ap-northeast-1.amazonaws.com",
						FormFields:         map[string]string{"key": "users/user-1/avatars/avatar.png"},
						ObjectKey:          "users/user-1/avatars/avatar.png",
						ExpiresAt:          expiresAt,
						MaxSizeBytes:       5 * 1024 * 1024,
						AllowedContentType: "image/png",
					}, nil
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)

		req := connect.NewRequest(&communityv1.CreateMyAvatarUploadRequest{
			Filename:    "avatar.png",
			ContentType: "image/png",
			SizeBytes:   1234,
		})

		res, err := handler.CreateMyAvatarUpload(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got := res.Msg.GetPresignedPostUrl(); got != "https://bucket.s3.ap-northeast-1.amazonaws.com" {
			t.Fatalf("expected presigned post url, got %q", got)
		}
		if got := res.Msg.GetFormFields()["key"]; got != "users/user-1/avatars/avatar.png" {
			t.Fatalf("expected key form field, got %q", got)
		}
		if got := res.Msg.GetAllowedContentType(); got != "image/png" {
			t.Fatalf("expected allowed content type %q, got %q", "image/png", got)
		}
	})

	t.Run("returns invalid argument for invalid content type", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandler(
			stubGetUserProfileUseCase{},
			stubUpdateMyProfileUseCase{},
			stubCreateMyAvatarUploadUseCase{
				execute: func(context.Context, usecase.CreateMyAvatarUploadInput) (*usecase.CreateMyAvatarUploadOutput, error) {
					return nil, usecase.ErrAvatarUploadContentTypeNotAllowed
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.CreateMyAvatarUploadRequest{
			ContentType: "text/plain",
			SizeBytes:   1234,
		})

		_, err := handler.CreateMyAvatarUpload(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})
}

func TestUserHandlerFinalizeMyAvatarUpload(t *testing.T) {
	t.Parallel()

	t.Run("returns updated user", func(t *testing.T) {
		t.Parallel()

		profile := newTestUserProfile(t, "user-1", "org-1", "Meshica Taro", "users/user-1/avatars/avatar.png", "新卒研修")
		handler := newTestUserHandlerWithFinalize(
			stubFinalizeMyAvatarUploadUseCase{
				execute: func(_ context.Context, input usecase.FinalizeMyAvatarUploadInput) (*communitymodel.UserProfile, error) {
					if input.UserID.Value() != "user-1" {
						t.Fatalf("expected user id %q, got %q", "user-1", input.UserID.Value())
					}
					if input.ObjectKey != "users/user-1/avatars/avatar.png" {
						t.Fatalf("expected object key %q, got %q", "users/user-1/avatars/avatar.png", input.ObjectKey)
					}
					return profile, nil
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)

		req := connect.NewRequest(&communityv1.FinalizeMyAvatarUploadRequest{
			ObjectKey: "users/user-1/avatars/avatar.png",
		})
		res, err := handler.FinalizeMyAvatarUpload(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got := res.Msg.GetUser().GetAvatarUrl(); got != "https://example.jp/users/user-1/avatars/avatar.png" {
			t.Fatalf("expected avatar url, got %q", got)
		}
	})

	t.Run("returns permission denied for other user object key", func(t *testing.T) {
		t.Parallel()

		handler := newTestUserHandlerWithFinalize(
			stubFinalizeMyAvatarUploadUseCase{
				execute: func(context.Context, usecase.FinalizeMyAvatarUploadInput) (*communitymodel.UserProfile, error) {
					return nil, usecase.ErrAvatarUploadObjectKeyForbidden
				},
			},
			stubAuthenticatedUserResolver{resolve: func(_ context.Context, _ http.Header) (communitymodel.UserID, error) {
				return newCommunityUserIDForTest(t, "user-1"), nil
			}},
		)
		req := connect.NewRequest(&communityv1.FinalizeMyAvatarUploadRequest{
			ObjectKey: "users/user-2/avatars/avatar.png",
		})

		_, err := handler.FinalizeMyAvatarUpload(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodePermissionDenied)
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

type stubCreateMyAvatarUploadUseCase struct {
	execute func(ctx context.Context, input usecase.CreateMyAvatarUploadInput) (*usecase.CreateMyAvatarUploadOutput, error)
}

func (s stubCreateMyAvatarUploadUseCase) Execute(ctx context.Context, input usecase.CreateMyAvatarUploadInput) (*usecase.CreateMyAvatarUploadOutput, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, input)
}

type stubFinalizeMyAvatarUploadUseCase struct {
	execute func(ctx context.Context, input usecase.FinalizeMyAvatarUploadInput) (*communitymodel.UserProfile, error)
}

func (s stubFinalizeMyAvatarUploadUseCase) Execute(ctx context.Context, input usecase.FinalizeMyAvatarUploadInput) (*communitymodel.UserProfile, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, input)
}

func newTestUserHandler(
	getUserProfileUseCase usecase.GetUserProfileUseCase,
	updateMyProfileUseCase usecase.UpdateMyProfileUseCase,
	createMyAvatarUploadUseCase usecase.CreateMyAvatarUploadUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
) *UserHandler {
	return NewUserHandler(
		getUserProfileUseCase,
		updateMyProfileUseCase,
		createMyAvatarUploadUseCase,
		stubFinalizeMyAvatarUploadUseCase{},
		authenticatedUserResolver,
		NewAvatarURLBuilder("https://example.jp"),
	)
}

func newTestUserHandlerWithFinalize(
	finalizeMyAvatarUploadUseCase usecase.FinalizeMyAvatarUploadUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
) *UserHandler {
	return NewUserHandler(
		stubGetUserProfileUseCase{},
		stubUpdateMyProfileUseCase{},
		stubCreateMyAvatarUploadUseCase{},
		finalizeMyAvatarUploadUseCase,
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
