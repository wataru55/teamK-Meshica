package usecase

import (
	"context"
	"errors"
	"testing"
)

func TestSyncIdentityUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns existing user", func(t *testing.T) {
		t.Parallel()

		useCase := NewSyncIdentityUseCase(
			stubSyncIdentityTokenVerifier{
				verifyAndFetchProfile: func(_ context.Context, accessToken string) (*SyncIdentityVerifiedProfile, error) {
					if accessToken != "token" {
						t.Fatalf("unexpected token: %q", accessToken)
					}
					return &SyncIdentityVerifiedProfile{AuthID: "auth-1", Email: "user@cyberagent.co.jp", Name: "User"}, nil
				},
			},
			stubSyncIdentityUserStore{
				findByAuthID: func(_ context.Context, authID string) (*SyncIdentityUserRecord, error) {
					if authID != "auth-1" {
						t.Fatalf("unexpected auth id: %q", authID)
					}
					return &SyncIdentityUserRecord{UserID: "user-1"}, nil
				},
			},
			stubSyncIdentityOrganizationResolver{},
		)

		res, err := useCase.Execute(context.Background(), "token")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got := res.GetIdentity().GetUserId(); got != "user-1" {
			t.Fatalf("unexpected user id: %q", got)
		}
		if res.GetIsNewUser() {
			t.Fatal("expected existing user")
		}
	})

	t.Run("creates user on first sync", func(t *testing.T) {
		t.Parallel()

		useCase := NewSyncIdentityUseCase(
			stubSyncIdentityTokenVerifier{
				verifyAndFetchProfile: func(_ context.Context, _ string) (*SyncIdentityVerifiedProfile, error) {
					return &SyncIdentityVerifiedProfile{AuthID: "auth-2", Email: "new.user@cyberagent.co.jp", Name: ""}, nil
				},
			},
			stubSyncIdentityUserStore{
				findByAuthID: func(_ context.Context, _ string) (*SyncIdentityUserRecord, error) {
					return nil, nil
				},
				create: func(_ context.Context, params SyncIdentityCreateUserParams) (*SyncIdentityUserRecord, error) {
					if params.AuthID != "auth-2" {
						t.Fatalf("unexpected auth id: %q", params.AuthID)
					}
					if params.OrganizationID != "org-1" {
						t.Fatalf("unexpected org id: %q", params.OrganizationID)
					}
					if params.Name != "new.user" {
						t.Fatalf("unexpected name: %q", params.Name)
					}
					return &SyncIdentityUserRecord{UserID: params.UserID}, nil
				},
			},
			stubSyncIdentityOrganizationResolver{
				resolveByEmailDomain: func(_ context.Context, email string) (string, error) {
					if email != "new.user@cyberagent.co.jp" {
						t.Fatalf("unexpected email: %q", email)
					}
					return "org-1", nil
				},
			},
		)

		res, err := useCase.Execute(context.Background(), "token")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if res.GetIdentity() == nil || res.GetIdentity().GetUserId() == "" {
			t.Fatal("expected user id")
		}
		if !res.GetIsNewUser() {
			t.Fatal("expected new user")
		}
	})

	t.Run("returns unauthenticated on empty token", func(t *testing.T) {
		t.Parallel()

		useCase := NewSyncIdentityUseCase(
			stubSyncIdentityTokenVerifier{},
			stubSyncIdentityUserStore{},
			stubSyncIdentityOrganizationResolver{},
		)

		_, err := useCase.Execute(context.Background(), "")
		if !errors.Is(err, ErrSyncIdentityAccessTokenRequired) {
			t.Fatalf("expected access token required, got %v", err)
		}
	})
}

type stubSyncIdentityTokenVerifier struct {
	verifyAndFetchProfile func(ctx context.Context, accessToken string) (*SyncIdentityVerifiedProfile, error)
}

func (s stubSyncIdentityTokenVerifier) VerifyAndFetchProfile(ctx context.Context, accessToken string) (*SyncIdentityVerifiedProfile, error) {
	if s.verifyAndFetchProfile == nil {
		return nil, ErrSyncIdentityUnauthenticated
	}
	return s.verifyAndFetchProfile(ctx, accessToken)
}

type stubSyncIdentityUserStore struct {
	findByAuthID func(ctx context.Context, authID string) (*SyncIdentityUserRecord, error)
	create       func(ctx context.Context, params SyncIdentityCreateUserParams) (*SyncIdentityUserRecord, error)
}

func (s stubSyncIdentityUserStore) FindByAuthID(ctx context.Context, authID string) (*SyncIdentityUserRecord, error) {
	if s.findByAuthID == nil {
		return nil, nil
	}
	return s.findByAuthID(ctx, authID)
}

func (s stubSyncIdentityUserStore) Create(ctx context.Context, params SyncIdentityCreateUserParams) (*SyncIdentityUserRecord, error) {
	if s.create == nil {
		return nil, nil
	}
	return s.create(ctx, params)
}

type stubSyncIdentityOrganizationResolver struct {
	resolveByEmailDomain func(ctx context.Context, email string) (string, error)
}

func (s stubSyncIdentityOrganizationResolver) ResolveByEmailDomain(ctx context.Context, email string) (string, error) {
	if s.resolveByEmailDomain == nil {
		return "", nil
	}
	return s.resolveByEmailDomain(ctx, email)
}
