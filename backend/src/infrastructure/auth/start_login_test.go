package auth

import (
	"context"
	"net/url"
	"testing"
)

func TestCognitoAuthorizationURLBuilderBuildAuthorizationURL(t *testing.T) {
	t.Parallel()

	builder := NewCognitoAuthorizationURLBuilder(CognitoAuthorizationConfig{
		AuthorizationEndpoint: "https://example.auth.ap-northeast-1.amazoncognito.com/oauth2/authorize",
		ClientID:              "client-id",
		RedirectURI:           "meshica://auth/callback",
		Scope:                 "openid profile email",
	})

	builtURL, err := builder.BuildAuthorizationURL("Perman")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	parsedURL, err := url.Parse(builtURL)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	query := parsedURL.Query()
	if got := query.Get("client_id"); got != "client-id" {
		t.Fatalf("unexpected client_id: %q", got)
	}
	if got := query.Get("response_type"); got != "code" {
		t.Fatalf("unexpected response_type: %q", got)
	}
	if got := query.Get("scope"); got != "openid profile email" {
		t.Fatalf("unexpected scope: %q", got)
	}
	if got := query.Get("redirect_uri"); got != "" {
		t.Fatalf("expected redirect_uri to be absent, got %q", got)
	}
	if got := query.Get("code_challenge"); got != "" {
		t.Fatalf("expected code_challenge to be absent, got %q", got)
	}
	if got := query.Get("code_challenge_method"); got != "" {
		t.Fatalf("expected code_challenge_method to be absent, got %q", got)
	}
	if got := query.Get("state"); got != "" {
		t.Fatalf("expected state to be absent, got %q", got)
	}
	if got := query.Get("identity_provider"); got != "Perman" {
		t.Fatalf("unexpected identity_provider: %q", got)
	}
}

func TestCognitoAuthorizationURLBuilderTokenEndpoint(t *testing.T) {
	t.Parallel()

	builder := NewCognitoAuthorizationURLBuilder(CognitoAuthorizationConfig{
		AuthorizationEndpoint: "https://example.auth.ap-northeast-1.amazoncognito.com/oauth2/authorize",
		ClientID:              "client-id",
		Scope:                 "openid profile email",
	})

	tokenEndpoint, err := builder.TokenEndpoint()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if tokenEndpoint != "https://example.auth.ap-northeast-1.amazoncognito.com/oauth2/token" {
		t.Fatalf("unexpected token endpoint: %q", tokenEndpoint)
	}
	if builder.ClientID() != "client-id" {
		t.Fatalf("unexpected client id: %q", builder.ClientID())
	}
}

func TestLoginMethodResolverResolveIdentityProvider(t *testing.T) {
	t.Parallel()

	resolver := NewLoginMethodResolver("DefaultProvider", map[string]string{
		"cyberagent.co.jp": "Perman",
	})

	identityProvider, err := resolver.ResolveIdentityProvider(context.Background(), "user@cyberagent.co.jp")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if identityProvider != "Perman" {
		t.Fatalf("unexpected identity provider: %q", identityProvider)
	}

	identityProvider, err = resolver.ResolveIdentityProvider(context.Background(), "user@example.com")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if identityProvider != "DefaultProvider" {
		t.Fatalf("unexpected identity provider: %q", identityProvider)
	}
}
