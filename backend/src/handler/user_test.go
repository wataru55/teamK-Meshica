package handler

import (
	"context"
	"errors"
	"net/http"
	"testing"

	"connectrpc.com/connect"
	communityv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

func TestUserHandlerGetUserProfile(t *testing.T) {
	t.Parallel()

	t.Run("returns profile and marks login user", func(t *testing.T) {
		t.Parallel()

		profile := newTestUserProfile(t, "user-1", "org-1", "Meshica Taro", "/avatars/user-1.png", "新卒研修")
		handler := NewUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error) {
				if userID.Value() != "user-1" {
					t.Fatalf("expected user id %q, got %q", "user-1", userID.Value())
				}
				return profile, nil
			},
		}, stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "user-1", nil }})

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
		if res.Msg.GetUser().GetAvatarPath() != "/avatars/user-1.png" {
			t.Fatalf("expected avatar path %q, got %q", "/avatars/user-1.png", res.Msg.GetUser().GetAvatarPath())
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
		handler := NewUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.UserProfile, error) {
				return profile, nil
			},
		}, stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "user-1", nil }})

		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-2"})

		res, err := handler.GetUserProfile(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if res.Msg.GetIsLoginUser() {
			t.Fatal("expected is_login_user to be false")
		}
	})

	t.Run("returns false without authorization header", func(t *testing.T) {
		t.Parallel()

		profile := newTestUserProfile(t, "user-1", "org-1", "Meshica Taro", "", "新卒研修")
		handler := NewUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.UserProfile, error) {
				return profile, nil
			},
		}, stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "", nil }})

		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-1"})

		res, err := handler.GetUserProfile(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if res.Msg.GetIsLoginUser() {
			t.Fatal("expected is_login_user to be false")
		}
		if res.Msg.GetUser().AvatarPath != nil {
			t.Fatal("expected avatar path to be omitted")
		}
	})

	t.Run("returns invalid argument on empty user id", func(t *testing.T) {
		t.Parallel()

		handler := NewUserHandler(stubGetUserProfileUseCase{}, stubLoginUserIDResolver{})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "   "})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})

	t.Run("returns not found from usecase", func(t *testing.T) {
		t.Parallel()

		handler := NewUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.UserProfile, error) {
				return nil, communitymodel.ErrUserProfileNotFound
			},
		}, stubLoginUserIDResolver{})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-404"})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeNotFound)
	})

	t.Run("returns internal on unexpected usecase error", func(t *testing.T) {
		t.Parallel()

		handler := NewUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.UserProfile, error) {
				return nil, errors.New("boom")
			},
		}, stubLoginUserIDResolver{})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-1"})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeInternal)
	})

	t.Run("returns unauthenticated on non bearer authorization", func(t *testing.T) {
		t.Parallel()

		profile := newTestUserProfile(t, "user-1", "org-1", "Meshica Taro", "/avatars/user-1.png", "新卒研修")
		handler := NewUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.UserProfile, error) {
				return profile, nil
			},
		}, stubLoginUserIDResolver{
			resolve: func(header http.Header) (string, error) {
				if header.Get("Authorization") == "Basic abc" {
					return "", errors.New("authorization header must use bearer token")
				}
				return "", nil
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
		handler := NewUserHandler(stubGetUserProfileUseCase{
			execute: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.UserProfile, error) {
				return profile, nil
			},
		}, stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "", errors.New("resolver failed") }})
		req := connect.NewRequest(&communityv1.GetUserProfileRequest{UserId: "user-1"})

		_, err := handler.GetUserProfile(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})
}

func TestUserHandlerUpdateMyProfile(t *testing.T) {
	t.Parallel()

	handler := NewUserHandler(stubGetUserProfileUseCase{}, stubLoginUserIDResolver{})
	req := connect.NewRequest(&communityv1.UpdateMyProfileRequest{})

	_, err := handler.UpdateMyProfile(context.Background(), req)
	assertConnectErrorCode(t, err, connect.CodeUnimplemented)
}

type stubGetUserProfileUseCase struct {
	execute func(ctx context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error)
}

func (s stubGetUserProfileUseCase) Execute(ctx context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, userID)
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
			communitymodel.NewUserID(userID),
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

type stubLoginUserIDResolver struct {
	resolve func(header http.Header) (string, error)
}

func (s stubLoginUserIDResolver) Resolve(header http.Header) (string, error) {
	if s.resolve == nil {
		return "", nil
	}
	return s.resolve(header)
}
