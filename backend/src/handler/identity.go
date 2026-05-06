package handler

import (
	"context"
	"errors"
	"strings"

	"connectrpc.com/connect"
	authv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/auth/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/auth/v1/authv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
)

var identityHandlerTracer = otel.Tracer("backend/src/handler/identity")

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
	ctx, span := identityHandlerTracer.Start(ctx, "IdentityHandler.StartLogin")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.auth.v1.IdentityService"),
		attribute.String("rpc.method", "StartLogin"),
		attribute.String("meshica.email_domain", emailDomain(req.Msg.GetEmail())),
	)

	if strings.TrimSpace(req.Msg.GetEmail()) == "" {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, errors.New("email is required"))
	}

	output, err := h.startLoginUseCase.Execute(ctx, usecase.StartLoginInput{
		Email: req.Msg.GetEmail(),
	})
	if err != nil {
		mappedErr := mapStartLoginError(err)
		span.RecordError(mappedErr)
		span.SetStatus(codes.Error, mappedErr.Error())
		return nil, mappedErr
	}
	span.SetAttributes(attribute.Bool("meshica.has_authorization_url", output.AuthorizationURL != ""))

	return connect.NewResponse(&authv1.StartLoginResponse{
		AuthorizationUrl: output.AuthorizationURL,
		TokenEndpoint:    output.TokenEndpoint,
		ClientId:         output.ClientID,
	}), nil
}

func mapStartLoginError(err error) error {
	switch {
	case errors.Is(err, usecase.ErrStartLoginEmailRequired),
		errors.Is(err, usecase.ErrStartLoginEmailInvalid),
		errors.Is(err, usecase.ErrStartLoginEmailDomainNotAllowed):
		return connect.NewError(connect.CodeInvalidArgument, err)
	default:
		return connect.NewError(connect.CodeInternal, err)
	}
}

func (h *IdentityHandler) SyncIdentity(
	ctx context.Context,
	req *connect.Request[authv1.SyncIdentityRequest],
) (*connect.Response[authv1.SyncIdentityResponse], error) {
	ctx, span := identityHandlerTracer.Start(ctx, "IdentityHandler.SyncIdentity")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.auth.v1.IdentityService"),
		attribute.String("rpc.method", "SyncIdentity"),
	)

	authorizationHeader := req.Header().Get("Authorization")
	if strings.TrimSpace(authorizationHeader) == "" {
		return nil, recordConnectError(span, connect.CodeUnauthenticated, usecase.ErrSyncIdentityAccessTokenRequired)
	}

	bearerToken, err := newBearerTokenFromAuthorizationHeader(authorizationHeader)
	if err != nil {
		return nil, recordConnectError(span, connect.CodeUnauthenticated, err)
	}

	response, err := h.syncIdentityUseCase.Execute(ctx, bearerToken)
	if err != nil {
		mappedErr := mapSyncIdentityError(err)
		span.RecordError(mappedErr)
		span.SetStatus(codes.Error, mappedErr.Error())
		return nil, mappedErr
	}
	if response.GetIdentity() != nil {
		span.SetAttributes(attribute.String("meshica.user_id", response.GetIdentity().GetUserId()))
	}
	span.SetAttributes(attribute.Bool("meshica.is_new_user", response.GetIsNewUser()))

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

func emailDomain(email string) string {
	_, domain, ok := strings.Cut(strings.ToLower(strings.TrimSpace(email)), "@")
	if !ok {
		return ""
	}
	return domain
}
