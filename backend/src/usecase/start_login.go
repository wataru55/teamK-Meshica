package usecase

import (
	"context"
	"errors"
	"net/mail"
	"strings"
)

const startLoginAllowedEmailDomain = "cyberagent.co.jp"

var (
	ErrStartLoginEmailRequired         = errors.New("email is required")
	ErrStartLoginEmailInvalid          = errors.New("email is invalid")
	ErrStartLoginEmailDomainNotAllowed = errors.New("email domain is not allowed")
)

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
	email := strings.TrimSpace(input.Email)
	if email == "" {
		return nil, ErrStartLoginEmailRequired
	}
	parsedAddress, err := mail.ParseAddress(email)
	if err != nil {
		return nil, ErrStartLoginEmailInvalid
	}
	if !strings.HasSuffix(strings.ToLower(parsedAddress.Address), "@"+startLoginAllowedEmailDomain) {
		return nil, ErrStartLoginEmailDomainNotAllowed
	}

	identityProvider, err := u.loginMethodResolver.ResolveIdentityProvider(ctx, email)
	if err != nil {
		return nil, err
	}

	authorizationURL, err := u.authorizationURLBuilder.BuildAuthorizationURL(identityProvider)
	if err != nil {
		return nil, err
	}
	tokenEndpoint, err := u.authorizationURLBuilder.TokenEndpoint()
	if err != nil {
		return nil, err
	}

	return &StartLoginOutput{
		AuthorizationURL: authorizationURL,
		TokenEndpoint:    tokenEndpoint,
		ClientID:         u.authorizationURLBuilder.ClientID(),
	}, nil
}
