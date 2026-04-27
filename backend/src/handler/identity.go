package handler

import (
	"context"
	"errors"
	"strings"

	"connectrpc.com/connect"
	authv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/auth/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/auth/v1/authv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

type IdentityHandler struct {
	authv1connect.UnimplementedIdentityServiceHandler
	startLoginUseCase   usecase.StartLoginUseCase
	syncIdentityUseCase usecase.SyncIdentityUseCase
}

func NewIdentityHandler(startLoginUseCase usecase.StartLoginUseCase, syncIdentityUseCase usecase.SyncIdentityUseCase) *IdentityHandler {
	return &IdentityHandler{
		startLoginUseCase:   startLoginUseCase,
		syncIdentityUseCase: syncIdentityUseCase,
	}
}

func (h *IdentityHandler) StartLogin(
	ctx context.Context,
	req *connect.Request[authv1.StartLoginRequest],
) (*connect.Response[authv1.StartLoginResponse], error) {
	if strings.TrimSpace(req.Msg.GetEmail()) == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("email is required"))
	}
	if strings.TrimSpace(req.Msg.GetPkceCodeChallenge()) == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("pkce_code_challenge is required"))
	}
	if req.Msg.GetPkceCodeChallengeMethod() != authv1.PkceCodeChallengeMethod_PKCE_CODE_CHALLENGE_METHOD_S256 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("pkce_code_challenge_method must be S256"))
	}

	output, err := h.startLoginUseCase.Execute(ctx, usecase.StartLoginInput{
		Email:             req.Msg.GetEmail(),
		PKCECodeChallenge: req.Msg.GetPkceCodeChallenge(),
	})
	if err != nil {
		return nil, mapStartLoginError(err)
	}

	return connect.NewResponse(&authv1.StartLoginResponse{
		AuthorizationUrl: output.AuthorizationURL,
	}), nil
}

func mapStartLoginError(err error) error {
	switch {
	case errors.Is(err, usecase.ErrStartLoginEmailRequired),
		errors.Is(err, usecase.ErrStartLoginEmailInvalid),
		errors.Is(err, usecase.ErrStartLoginEmailDomainNotAllowed),
		errors.Is(err, usecase.ErrStartLoginPKCECodeChallengeRequired):
		return connect.NewError(connect.CodeInvalidArgument, err)
	default:
		return connect.NewError(connect.CodeInternal, err)
	}
}

func (h *IdentityHandler) SyncIdentity(
	ctx context.Context,
	req *connect.Request[authv1.SyncIdentityRequest],
) (*connect.Response[authv1.SyncIdentityResponse], error) {
	authorizationHeader := req.Header().Get("Authorization")
	if strings.TrimSpace(authorizationHeader) == "" {
		return nil, connect.NewError(connect.CodeUnauthenticated, usecase.ErrSyncIdentityAccessTokenRequired)
	}

	bearerToken, err := newBearerTokenFromAuthorizationHeader(authorizationHeader)
	if err != nil {
		return nil, connect.NewError(connect.CodeUnauthenticated, err)
	}

	response, err := h.syncIdentityUseCase.Execute(ctx, bearerToken)
	if err != nil {
		return nil, mapSyncIdentityError(err)
	}

	return connect.NewResponse(response), nil
}

func mapSyncIdentityError(err error) error {
	switch {
	case errors.Is(err, usecase.ErrSyncIdentityAccessTokenRequired),
		errors.Is(err, usecase.ErrSyncIdentityUnauthenticated):
		return connect.NewError(connect.CodeUnauthenticated, err)
	case errors.Is(err, usecase.ErrSyncIdentityOrganizationNotFound):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	default:
		return connect.NewError(connect.CodeInternal, err)
	}
}

func newBearerTokenFromAuthorizationHeader(value string) (string, error) {
	authorizationHeader := authHeader(value)
	return authorizationHeader.bearerToken()
}
