package usecase

import (
	"context"
	"errors"
	"testing"
)

func TestStartLoginUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("builds authorization url after resolving provider", func(t *testing.T) {
		t.Parallel()

		useCase := NewStartLoginUseCase(
			stubStartLoginMethodResolver{
				resolveIdentityProvider: func(_ context.Context, email string) (string, error) {
					if email != "user@cyberagent.co.jp" {
						t.Fatalf("unexpected email: %q", email)
					}
					return "Perman", nil
				},
			},
			stubStartLoginAuthorizationURLBuilder{
				buildAuthorizationURL: func(identityProvider string) (string, error) {
					if identityProvider != "Perman" {
						t.Fatalf("unexpected provider: %q", identityProvider)
					}
					return "https://example.com/oauth2/authorize", nil
				},
				tokenEndpoint: func() (string, error) {
					return "https://example.com/oauth2/token", nil
				},
				clientID: "client-id",
			},
		)

		output, err := useCase.Execute(context.Background(), StartLoginInput{
			Email: " user@cyberagent.co.jp ",
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if output.AuthorizationURL != "https://example.com/oauth2/authorize" {
			t.Fatalf("unexpected authorization url: %q", output.AuthorizationURL)
		}
		if output.TokenEndpoint != "https://example.com/oauth2/token" {
			t.Fatalf("unexpected token endpoint: %q", output.TokenEndpoint)
		}
		if output.ClientID != "client-id" {
			t.Fatalf("unexpected client id: %q", output.ClientID)
		}
	})

	t.Run("returns invalid input errors", func(t *testing.T) {
		t.Parallel()

		useCase := NewStartLoginUseCase(
			stubStartLoginMethodResolver{},
			stubStartLoginAuthorizationURLBuilder{},
		)

		testCases := []struct {
			name  string
			input StartLoginInput
			want  error
		}{
			{name: "empty email", input: StartLoginInput{}, want: ErrStartLoginEmailRequired},
			{name: "invalid email", input: StartLoginInput{Email: "invalid"}, want: ErrStartLoginEmailInvalid},
			{name: "disallowed domain", input: StartLoginInput{Email: "user@example.com"}, want: ErrStartLoginEmailDomainNotAllowed},
		}

		for _, tt := range testCases {
			tt := tt
			t.Run(tt.name, func(t *testing.T) {
				t.Parallel()

				_, err := useCase.Execute(context.Background(), tt.input)
				if !errors.Is(err, tt.want) {
					t.Fatalf("expected %v, got %v", tt.want, err)
				}
			})
		}
	})
}

type stubStartLoginMethodResolver struct {
	resolveIdentityProvider func(ctx context.Context, email string) (string, error)
}

func (s stubStartLoginMethodResolver) ResolveIdentityProvider(ctx context.Context, email string) (string, error) {
	if s.resolveIdentityProvider == nil {
		return "", nil
	}
	return s.resolveIdentityProvider(ctx, email)
}

type stubStartLoginAuthorizationURLBuilder struct {
	buildAuthorizationURL func(identityProvider string) (string, error)
	tokenEndpoint         func() (string, error)
	clientID              string
}

func (s stubStartLoginAuthorizationURLBuilder) BuildAuthorizationURL(identityProvider string) (string, error) {
	if s.buildAuthorizationURL == nil {
		return "", nil
	}
	return s.buildAuthorizationURL(identityProvider)
}

func (s stubStartLoginAuthorizationURLBuilder) TokenEndpoint() (string, error) {
	if s.tokenEndpoint == nil {
		return "", nil
	}
	return s.tokenEndpoint()
}

func (s stubStartLoginAuthorizationURLBuilder) ClientID() string {
	return s.clientID
}
