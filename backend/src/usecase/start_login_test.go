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
				buildAuthorizationURL: func(pkceCodeChallenge, identityProvider string) (string, error) {
					if pkceCodeChallenge != "challenge" {
						t.Fatalf("unexpected challenge: %q", pkceCodeChallenge)
					}
					if identityProvider != "Perman" {
						t.Fatalf("unexpected provider: %q", identityProvider)
					}
					return "https://example.com/oauth2/authorize", nil
				},
			},
		)

		output, err := useCase.Execute(context.Background(), StartLoginInput{
			Email:             " user@cyberagent.co.jp ",
			PKCECodeChallenge: " challenge ",
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if output.AuthorizationURL != "https://example.com/oauth2/authorize" {
			t.Fatalf("unexpected authorization url: %q", output.AuthorizationURL)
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
			{name: "empty email", input: StartLoginInput{PKCECodeChallenge: "challenge"}, want: ErrStartLoginEmailRequired},
			{name: "invalid email", input: StartLoginInput{Email: "invalid", PKCECodeChallenge: "challenge"}, want: ErrStartLoginEmailInvalid},
			{name: "disallowed domain", input: StartLoginInput{Email: "user@example.com", PKCECodeChallenge: "challenge"}, want: ErrStartLoginEmailDomainNotAllowed},
			{name: "empty challenge", input: StartLoginInput{Email: "user@cyberagent.co.jp"}, want: ErrStartLoginPKCECodeChallengeRequired},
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
	buildAuthorizationURL func(pkceCodeChallenge, identityProvider string) (string, error)
}

func (s stubStartLoginAuthorizationURLBuilder) BuildAuthorizationURL(pkceCodeChallenge, identityProvider string) (string, error) {
	if s.buildAuthorizationURL == nil {
		return "", nil
	}
	return s.buildAuthorizationURL(pkceCodeChallenge, identityProvider)
}
