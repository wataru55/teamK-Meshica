package usecase

import (
	"context"
	"errors"
	"net/mail"
	"strings"
)

const startLoginAllowedEmailDomain = "cyberagent.co.jp"

var (
	ErrStartLoginEmailRequired             = errors.New("email is required")
	ErrStartLoginEmailInvalid              = errors.New("email is invalid")
	ErrStartLoginEmailDomainNotAllowed     = errors.New("email domain is not allowed")
	ErrStartLoginPKCECodeChallengeRequired = errors.New("pkce_code_challenge is required")
)

type StartLoginMethodResolver interface {
	ResolveIdentityProvider(ctx context.Context, email string) (string, error)
}

type StartLoginAuthorizationURLBuilder interface {
	BuildAuthorizationURL(pkceCodeChallenge, identityProvider string) (string, error)
}

type StartLoginUseCase interface {
	Execute(ctx context.Context, input StartLoginInput) (*StartLoginOutput, error)
}

type StartLoginInput struct {
	Email             string
	PKCECodeChallenge string
}

type StartLoginOutput struct {
	AuthorizationURL string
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

	pkceCodeChallenge := strings.TrimSpace(input.PKCECodeChallenge)
	if pkceCodeChallenge == "" {
		return nil, ErrStartLoginPKCECodeChallengeRequired
	}

	identityProvider, err := u.loginMethodResolver.ResolveIdentityProvider(ctx, email)
	if err != nil {
		return nil, err
	}

	authorizationURL, err := u.authorizationURLBuilder.BuildAuthorizationURL(pkceCodeChallenge, identityProvider)
	if err != nil {
		return nil, err
	}

	return &StartLoginOutput{
		AuthorizationURL: authorizationURL,
	}, nil
}
