package handler

import (
	"context"
	"errors"
	"testing"

	"connectrpc.com/connect"
	authv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/auth/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

func TestIdentityHandlerStartLogin(t *testing.T) {
	t.Parallel()

	t.Run("returns authorization url", func(t *testing.T) {
		t.Parallel()

		handler := NewIdentityHandler(stubStartLoginUseCase{
			execute: func(_ context.Context, input usecase.StartLoginInput) (*usecase.StartLoginOutput, error) {
				if input.Email != "user@example.com" {
					t.Fatalf("unexpected email: %q", input.Email)
				}
				if input.PKCECodeChallenge != "challenge" {
					t.Fatalf("unexpected challenge: %q", input.PKCECodeChallenge)
				}
				return &usecase.StartLoginOutput{
					AuthorizationURL: "https://example.com/oauth2/authorize",
				}, nil
			},
		}, stubSyncIdentityUseCase{})

		res, err := handler.StartLogin(context.Background(), connect.NewRequest(&authv1.StartLoginRequest{
			Email:                   "user@example.com",
			PkceCodeChallenge:       "challenge",
			PkceCodeChallengeMethod: authv1.PkceCodeChallengeMethod_PKCE_CODE_CHALLENGE_METHOD_S256,
		}))
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got := res.Msg.GetAuthorizationUrl(); got != "https://example.com/oauth2/authorize" {
			t.Fatalf("unexpected authorization url: %q", got)
		}
	})

	t.Run("returns invalid argument for invalid request", func(t *testing.T) {
		t.Parallel()

		handler := NewIdentityHandler(stubStartLoginUseCase{}, stubSyncIdentityUseCase{})

		testCases := []struct {
			name string
			req  *authv1.StartLoginRequest
		}{
			{name: "empty email", req: &authv1.StartLoginRequest{PkceCodeChallenge: "challenge", PkceCodeChallengeMethod: authv1.PkceCodeChallengeMethod_PKCE_CODE_CHALLENGE_METHOD_S256}},
			{name: "empty challenge", req: &authv1.StartLoginRequest{Email: "user@example.com", PkceCodeChallengeMethod: authv1.PkceCodeChallengeMethod_PKCE_CODE_CHALLENGE_METHOD_S256}},
			{name: "unsupported method", req: &authv1.StartLoginRequest{Email: "user@example.com", PkceCodeChallenge: "challenge"}},
		}

		for _, tt := range testCases {
			tt := tt
			t.Run(tt.name, func(t *testing.T) {
				t.Parallel()

				_, err := handler.StartLogin(context.Background(), connect.NewRequest(tt.req))
				assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
			})
		}
	})

	t.Run("maps usecase validation errors to invalid argument", func(t *testing.T) {
		t.Parallel()

		handler := NewIdentityHandler(stubStartLoginUseCase{
			execute: func(_ context.Context, _ usecase.StartLoginInput) (*usecase.StartLoginOutput, error) {
				return nil, usecase.ErrStartLoginEmailInvalid
			},
		}, stubSyncIdentityUseCase{})

		_, err := handler.StartLogin(context.Background(), connect.NewRequest(&authv1.StartLoginRequest{
			Email:                   "user@example.com",
			PkceCodeChallenge:       "challenge",
			PkceCodeChallengeMethod: authv1.PkceCodeChallengeMethod_PKCE_CODE_CHALLENGE_METHOD_S256,
		}))
		assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})

	t.Run("maps unexpected errors to internal", func(t *testing.T) {
		t.Parallel()

		handler := NewIdentityHandler(stubStartLoginUseCase{
			execute: func(_ context.Context, _ usecase.StartLoginInput) (*usecase.StartLoginOutput, error) {
				return nil, errors.New("boom")
			},
		}, stubSyncIdentityUseCase{})

		_, err := handler.StartLogin(context.Background(), connect.NewRequest(&authv1.StartLoginRequest{
			Email:                   "user@example.com",
			PkceCodeChallenge:       "challenge",
			PkceCodeChallengeMethod: authv1.PkceCodeChallengeMethod_PKCE_CODE_CHALLENGE_METHOD_S256,
		}))
		assertConnectErrorCode(t, err, connect.CodeInternal)
	})
}

func TestIdentityHandlerSyncIdentity(t *testing.T) {
	t.Parallel()

	t.Run("returns identity response", func(t *testing.T) {
		t.Parallel()

		handler := NewIdentityHandler(stubStartLoginUseCase{}, stubSyncIdentityUseCase{
			execute: func(_ context.Context, accessToken string) (*authv1.SyncIdentityResponse, error) {
				if accessToken != "token-value" {
					t.Fatalf("unexpected token: %q", accessToken)
				}
				return &authv1.SyncIdentityResponse{
					Identity:  &authv1.Identity{UserId: "user-1"},
					IsNewUser: true,
				}, nil
			},
		})

		req := connect.NewRequest(&authv1.SyncIdentityRequest{})
		req.Header().Set("Authorization", "Bearer token-value")

		res, err := handler.SyncIdentity(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got := res.Msg.GetIdentity().GetUserId(); got != "user-1" {
			t.Fatalf("unexpected user id: %q", got)
		}
		if !res.Msg.GetIsNewUser() {
			t.Fatal("expected is_new_user to be true")
		}
	})

	t.Run("returns unauthenticated without authorization header", func(t *testing.T) {
		t.Parallel()

		handler := NewIdentityHandler(stubStartLoginUseCase{}, stubSyncIdentityUseCase{})
		_, err := handler.SyncIdentity(context.Background(), connect.NewRequest(&authv1.SyncIdentityRequest{}))
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})

	t.Run("returns unauthenticated on invalid authorization header", func(t *testing.T) {
		t.Parallel()

		handler := NewIdentityHandler(stubStartLoginUseCase{}, stubSyncIdentityUseCase{})
		req := connect.NewRequest(&authv1.SyncIdentityRequest{})
		req.Header().Set("Authorization", "Basic abc")

		_, err := handler.SyncIdentity(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})

	t.Run("maps unauthenticated errors", func(t *testing.T) {
		t.Parallel()

		handler := NewIdentityHandler(stubStartLoginUseCase{}, stubSyncIdentityUseCase{
			execute: func(_ context.Context, _ string) (*authv1.SyncIdentityResponse, error) {
				return nil, usecase.ErrSyncIdentityUnauthenticated
			},
		})
		req := connect.NewRequest(&authv1.SyncIdentityRequest{})
		req.Header().Set("Authorization", "Bearer token-value")

		_, err := handler.SyncIdentity(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})
}

type stubStartLoginUseCase struct {
	execute func(ctx context.Context, input usecase.StartLoginInput) (*usecase.StartLoginOutput, error)
}

func (s stubStartLoginUseCase) Execute(ctx context.Context, input usecase.StartLoginInput) (*usecase.StartLoginOutput, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, input)
}

type stubSyncIdentityUseCase struct {
	execute func(ctx context.Context, accessToken string) (*authv1.SyncIdentityResponse, error)
}

func (s stubSyncIdentityUseCase) Execute(ctx context.Context, accessToken string) (*authv1.SyncIdentityResponse, error) {
	if s.execute == nil {
		return nil, nil
	}
	return s.execute(ctx, accessToken)
}
