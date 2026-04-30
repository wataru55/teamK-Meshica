package auth

import (
	"context"
	"errors"
	"net/http"
	"testing"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	"github.com/golang-jwt/jwt/v5"
)

func TestAuthenticatedUserResolverResolve(t *testing.T) {
	t.Parallel()

	wantUserID, err := communitymodel.NewUserID("user-1")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	resolver := NewAuthenticatedUserResolver(
		stubTokenVerifier{
			verify: func(_ context.Context, header http.Header) (authhandler.VerifiedToken, error) {
				if header.Get("Authorization") != "Bearer token" {
					t.Fatalf("unexpected authorization header: %q", header.Get("Authorization"))
				}
				return "verified-token", nil
			},
		},
		stubVerifiedTokenUserResolver{
			resolveUserID: func(_ context.Context, token authhandler.VerifiedToken) (communitymodel.UserID, error) {
				if token != "verified-token" {
					t.Fatalf("unexpected token: %#v", token)
				}
				return wantUserID, nil
			},
		},
	)

	header := http.Header{}
	header.Set("Authorization", "Bearer token")

	got, err := resolver.Resolve(context.Background(), header)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if !got.Equal(wantUserID) {
		t.Fatalf("expected %q, got %q", wantUserID.Value(), got.Value())
	}
}

func TestCognitoSubjectIDExtractorExtractID(t *testing.T) {
	t.Parallel()

	extractor := NewCognitoSubjectIDExtractor()

	token := cognitoVerifiedToken{
		claims: &cognitoAccessTokenClaims{
			RegisteredClaims: jwt.RegisteredClaims{
				Subject: "subject-1",
			},
		},
	}

	got, err := extractor.ExtractID(token)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got != "subject-1" {
		t.Fatalf("expected %q, got %q", "subject-1", got)
	}
}

func TestVerifiedTokenUserResolverResolveUserID(t *testing.T) {
	t.Parallel()

	wantUserID, err := communitymodel.NewUserID("user-1")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	resolver := NewVerifiedTokenUserResolver(
		stubIDExtractor{
			extractID: func(token authhandler.VerifiedToken) (string, error) {
				if token != "verified-token" {
					t.Fatalf("unexpected token: %#v", token)
				}
				return "external-1", nil
			},
		},
		stubUserIDResolver{
			resolveUserID: func(_ context.Context, externalID string) (communitymodel.UserID, error) {
				if externalID != "external-1" {
					t.Fatalf("unexpected external id: %q", externalID)
				}
				return wantUserID, nil
			},
		},
	)

	got, err := resolver.ResolveUserID(context.Background(), "verified-token")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if !got.Equal(wantUserID) {
		t.Fatalf("expected %q, got %q", wantUserID.Value(), got.Value())
	}
}

type stubTokenVerifier struct {
	verify func(ctx context.Context, header http.Header) (authhandler.VerifiedToken, error)
}

func (s stubTokenVerifier) Verify(ctx context.Context, header http.Header) (authhandler.VerifiedToken, error) {
	if s.verify == nil {
		return nil, errors.New("verify is not configured")
	}
	return s.verify(ctx, header)
}

type stubVerifiedTokenUserResolver struct {
	resolveUserID func(ctx context.Context, token authhandler.VerifiedToken) (communitymodel.UserID, error)
}

func (s stubVerifiedTokenUserResolver) ResolveUserID(ctx context.Context, token authhandler.VerifiedToken) (communitymodel.UserID, error) {
	if s.resolveUserID == nil {
		return communitymodel.UserID{}, errors.New("resolveUserID is not configured")
	}
	return s.resolveUserID(ctx, token)
}

type stubIDExtractor struct {
	extractID func(token authhandler.VerifiedToken) (string, error)
}

func (s stubIDExtractor) ExtractID(token authhandler.VerifiedToken) (string, error) {
	if s.extractID == nil {
		return "", errors.New("extractID is not configured")
	}
	return s.extractID(token)
}

type stubUserIDResolver struct {
	resolveUserID func(ctx context.Context, externalID string) (communitymodel.UserID, error)
}

func (s stubUserIDResolver) ResolveUserID(ctx context.Context, externalID string) (communitymodel.UserID, error) {
	if s.resolveUserID == nil {
		return communitymodel.UserID{}, errors.New("resolveUserID is not configured")
	}
	return s.resolveUserID(ctx, externalID)
}
