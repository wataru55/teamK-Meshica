package usecase

import (
	"context"
	"errors"
	"net/mail"
	"strings"

	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

const startLoginAllowedEmailDomain = "cyberagent.co.jp"

var (
	ErrStartLoginEmailRequired         = errors.New("email is required")
	ErrStartLoginEmailInvalid          = errors.New("email is invalid")
	ErrStartLoginEmailDomainNotAllowed = errors.New("email domain is not allowed")
)

var startLoginTracer = otel.Tracer("backend/src/usecase/start_login")

type StartLoginMethodResolver interface {
	ResolveIdentityProvider(ctx context.Context, email string) (string, error)
}

type StartLoginAuthorizationURLBuilder interface {
	BuildAuthorizationURL(identityProvider string) (string, error)
	TokenEndpoint() (string, error)
	ClientID() string
}

type StartLoginUseCase interface {
	Execute(ctx context.Context, input StartLoginInput) (*StartLoginOutput, error)
}

type StartLoginInput struct {
	Email string
}

type StartLoginOutput struct {
	AuthorizationURL string
	TokenEndpoint    string
	ClientID         string
}

type startLoginUseCase struct {
	loginMethodResolver     StartLoginMethodResolver
	authorizationURLBuilder StartLoginAuthorizationURLBuilder
}

func NewStartLoginUseCase(
	loginMethodResolver StartLoginMethodResolver,
	authorizationURLBuilder StartLoginAuthorizationURLBuilder,
) StartLoginUseCase {
	return &startLoginUseCase{
		loginMethodResolver:     loginMethodResolver,
		authorizationURLBuilder: authorizationURLBuilder,
	}
}

func (u *startLoginUseCase) Execute(ctx context.Context, input StartLoginInput) (*StartLoginOutput, error) {
	ctx, span := startLoginTracer.Start(ctx, "StartLoginUseCase.Execute")
	defer span.End()

	email := strings.TrimSpace(input.Email)
	span.SetAttributes(attribute.String("meshica.email_domain", startLoginEmailDomain(email)))
	if email == "" {
		recordStartLoginUseCaseError(span, ErrStartLoginEmailRequired)
		return nil, ErrStartLoginEmailRequired
	}
	parsedAddress, err := mail.ParseAddress(email)
	if err != nil {
		recordStartLoginUseCaseError(span, ErrStartLoginEmailInvalid)
		return nil, ErrStartLoginEmailInvalid
	}
	if !strings.HasSuffix(strings.ToLower(parsedAddress.Address), "@"+startLoginAllowedEmailDomain) {
		recordStartLoginUseCaseError(span, ErrStartLoginEmailDomainNotAllowed)
		return nil, ErrStartLoginEmailDomainNotAllowed
	}

	identityProvider, err := u.loginMethodResolver.ResolveIdentityProvider(ctx, email)
	if err != nil {
		recordStartLoginUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Bool("meshica.has_identity_provider", strings.TrimSpace(identityProvider) != ""))

	authorizationURL, err := u.authorizationURLBuilder.BuildAuthorizationURL(identityProvider)
	if err != nil {
		recordStartLoginUseCaseError(span, err)
		return nil, err
	}
	tokenEndpoint, err := u.authorizationURLBuilder.TokenEndpoint()
	if err != nil {
		recordStartLoginUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(
		attribute.Bool("meshica.has_authorization_url", authorizationURL != ""),
		attribute.Bool("meshica.has_token_endpoint", tokenEndpoint != ""),
		attribute.Bool("meshica.has_client_id", strings.TrimSpace(u.authorizationURLBuilder.ClientID()) != ""),
	)

	return &StartLoginOutput{
		AuthorizationURL: authorizationURL,
		TokenEndpoint:    tokenEndpoint,
		ClientID:         u.authorizationURLBuilder.ClientID(),
	}, nil
}

func recordStartLoginUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func startLoginEmailDomain(email string) string {
	_, domain, ok := strings.Cut(strings.ToLower(strings.TrimSpace(email)), "@")
	if !ok {
		return ""
	}
	return domain
}
