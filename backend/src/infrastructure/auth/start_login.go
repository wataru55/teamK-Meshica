package auth

import (
	"context"
	"errors"
	"fmt"
	"net/mail"
	"net/url"
	"os"
	"strings"
)

var (
	ErrCognitoAuthorizationConfigInvalid = errors.New("cognito authorization config is invalid")
)

type CognitoAuthorizationConfig struct {
	AuthorizationEndpoint string
	ClientID              string
	RedirectURI           string
	Scope                 string
}

func LoadCognitoAuthorizationConfigFromEnv() CognitoAuthorizationConfig {
	scope := strings.TrimSpace(os.Getenv("AUTH_START_LOGIN_COGNITO_SCOPE"))
	if scope == "" {
		scope = "openid profile email"
	}

	redirectURI := strings.TrimSpace(os.Getenv("AUTH_START_LOGIN_CALLBACK_URL_MOBILE"))
	if redirectURI == "" {
		redirectURI = strings.TrimSpace(os.Getenv("AUTH_START_LOGIN_CALLBACK_URL_WEB"))
	}

	return CognitoAuthorizationConfig{
		AuthorizationEndpoint: strings.TrimSpace(os.Getenv("AUTH_START_LOGIN_COGNITO_AUTHORIZATION_ENDPOINT")),
		ClientID:              strings.TrimSpace(os.Getenv("AUTH_START_LOGIN_COGNITO_CLIENT_ID")),
		RedirectURI:           redirectURI,
		Scope:                 scope,
	}
}

type CognitoAuthorizationURLBuilder struct {
	config CognitoAuthorizationConfig
}

func NewCognitoAuthorizationURLBuilder(config CognitoAuthorizationConfig) *CognitoAuthorizationURLBuilder {
	return &CognitoAuthorizationURLBuilder{config: config}
}

func (b *CognitoAuthorizationURLBuilder) BuildAuthorizationURL(identityProvider string) (string, error) {
	if strings.TrimSpace(b.config.AuthorizationEndpoint) == "" ||
		strings.TrimSpace(b.config.ClientID) == "" ||
		strings.TrimSpace(b.config.Scope) == "" {
		return "", ErrCognitoAuthorizationConfigInvalid
	}

	parsedURL, err := url.Parse(strings.TrimSpace(b.config.AuthorizationEndpoint))
	if err != nil {
		return "", fmt.Errorf("parse cognito authorization url: %w", err)
	}

	query := parsedURL.Query()
	query.Set("client_id", b.config.ClientID)
	query.Set("response_type", "code")
	query.Set("scope", b.config.Scope)
	if strings.TrimSpace(identityProvider) != "" {
		query.Set("identity_provider", identityProvider)
	}
	parsedURL.RawQuery = query.Encode()

	return parsedURL.String(), nil
}

func (b *CognitoAuthorizationURLBuilder) TokenEndpoint() (string, error) {
	if strings.TrimSpace(b.config.AuthorizationEndpoint) == "" {
		return "", ErrCognitoAuthorizationConfigInvalid
	}

	parsedURL, err := url.Parse(strings.TrimSpace(b.config.AuthorizationEndpoint))
	if err != nil {
		return "", fmt.Errorf("parse cognito authorization url: %w", err)
	}
	parsedURL.Path = "/oauth2/token"
	parsedURL.RawQuery = ""
	parsedURL.Fragment = ""
	return parsedURL.String(), nil
}

func (b *CognitoAuthorizationURLBuilder) ClientID() string {
	return b.config.ClientID
}

type LoginMethodResolver struct {
	defaultIdentityProvider string
	domainIdentityProviders map[string]string
}

func NewLoginMethodResolver(defaultIdentityProvider string, domainIdentityProviders map[string]string) *LoginMethodResolver {
	cloned := make(map[string]string, len(domainIdentityProviders))
	for domain, provider := range domainIdentityProviders {
		normalizedDomain := strings.ToLower(strings.TrimSpace(domain))
		normalizedProvider := strings.TrimSpace(provider)
		if normalizedDomain == "" || normalizedProvider == "" {
			continue
		}
		cloned[normalizedDomain] = normalizedProvider
	}

	return &LoginMethodResolver{
		defaultIdentityProvider: strings.TrimSpace(defaultIdentityProvider),
		domainIdentityProviders: cloned,
	}
}

func LoadLoginMethodResolverFromEnv() (*LoginMethodResolver, error) {
	domainIdentityProviders := map[string]string{}
	return NewLoginMethodResolver(
		strings.TrimSpace(os.Getenv("AUTH_START_LOGIN_COGNITO_IDENTITY_PROVIDER")),
		domainIdentityProviders,
	), nil
}

func (r *LoginMethodResolver) ResolveIdentityProvider(_ context.Context, email string) (string, error) {
	parsedAddress, err := mail.ParseAddress(strings.TrimSpace(email))
	if err != nil {
		return "", err
	}

	_, domain, found := strings.Cut(strings.ToLower(parsedAddress.Address), "@")
	if !found {
		return "", nil
	}

	if identityProvider, ok := r.domainIdentityProviders[domain]; ok {
		return identityProvider, nil
	}

	return r.defaultIdentityProvider, nil
}
