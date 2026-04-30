package auth

import (
	"context"
	"errors"
	"net/http"
	"os"
	"strings"

	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
)

var ErrCognitoTokenVerifierNotConfigured = errors.New("cognito token verifier is not configured")

type CognitoTokenVerifier struct {
	httpClient *http.Client
	userPoolID string
	clientID   string
}

type cognitoVerifiedToken struct {
	claims *cognitoAccessTokenClaims
}

func NewCognitoTokenVerifier(httpClient *http.Client, userPoolID, clientID string) (*CognitoTokenVerifier, error) {
	if strings.TrimSpace(userPoolID) == "" || strings.TrimSpace(clientID) == "" {
		return nil, ErrCognitoTokenVerifierNotConfigured
	}
	if httpClient == nil {
		httpClient = http.DefaultClient
	}

	return &CognitoTokenVerifier{
		httpClient: httpClient,
		userPoolID: strings.TrimSpace(userPoolID),
		clientID:   strings.TrimSpace(clientID),
	}, nil
}

func NewCognitoTokenVerifierFromEnv() (*CognitoTokenVerifier, error) {
	return NewCognitoTokenVerifier(
		http.DefaultClient,
		os.Getenv("AUTH_SYNC_IDENTITY_COGNITO_USER_POOL_ID"),
		os.Getenv("AUTH_START_LOGIN_COGNITO_CLIENT_ID"),
	)
}

func (v *CognitoTokenVerifier) Verify(ctx context.Context, header http.Header) (authhandler.VerifiedToken, error) {
	authorizationHeader := NewAuthorizationHeader(header.Get("Authorization"))

	bearerToken, err := authorizationHeader.BearerToken()
	if err != nil {
		return nil, err
	}
	if bearerToken.IsZero() {
		return nil, errors.New("authorization token is required")
	}

	syncVerifier := NewCognitoSyncIdentityVerifier(v.httpClient, v.userPoolID, v.clientID)
	configuration, err := syncVerifier.loadOIDCConfiguration(ctx)
	if err != nil {
		return nil, err
	}
	claims, err := syncVerifier.verifyAccessToken(ctx, bearerToken.value, configuration)
	if err != nil {
		return nil, err
	}

	return cognitoVerifiedToken{claims: claims}, nil
}
