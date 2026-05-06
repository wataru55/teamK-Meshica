package auth

import (
	"context"
	"crypto/rsa"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"math/big"
	"net/http"
	"net/url"
	"os"
	"strings"

	"github.com/golang-jwt/jwt/v5"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var cognitoSyncIdentityTracer = otel.Tracer("backend/src/infrastructure/auth/cognito_sync_identity")

type cognitoOIDCConfiguration struct {
	Issuer           string `json:"issuer"`
	JWKSURI          string `json:"jwks_uri"`
	UserInfoEndpoint string `json:"userinfo_endpoint"`
}

type cognitoJWKSet struct {
	Keys []cognitoJWK `json:"keys"`
}

type cognitoJWK struct {
	Kid string `json:"kid"`
	Kty string `json:"kty"`
	Use string `json:"use"`
	Alg string `json:"alg"`
	N   string `json:"n"`
	E   string `json:"e"`
}

type cognitoAccessTokenClaims struct {
	TokenUse string `json:"token_use"`
	ClientID string `json:"client_id"`
	Scope    string `json:"scope"`
	jwt.RegisteredClaims
}

type cognitoUserInfo struct {
	Sub   string `json:"sub"`
	Email string `json:"email"`
	Name  string `json:"name"`
}

type CognitoSyncIdentityVerifier struct {
	httpClient *http.Client
	userPoolID string
	clientID   string
}

func NewCognitoSyncIdentityVerifier(httpClient *http.Client, userPoolID, clientID string) *CognitoSyncIdentityVerifier {
	if httpClient == nil {
		httpClient = http.DefaultClient
	}
	return &CognitoSyncIdentityVerifier{
		httpClient: httpClient,
		userPoolID: strings.TrimSpace(userPoolID),
		clientID:   strings.TrimSpace(clientID),
	}
}

func NewCognitoSyncIdentityVerifierFromEnv() *CognitoSyncIdentityVerifier {
	return NewCognitoSyncIdentityVerifier(
		http.DefaultClient,
		os.Getenv("AUTH_SYNC_IDENTITY_COGNITO_USER_POOL_ID"),
		os.Getenv("AUTH_START_LOGIN_COGNITO_CLIENT_ID"),
	)
}

func (v *CognitoSyncIdentityVerifier) VerifyAndFetchProfile(ctx context.Context, accessToken string) (*usecase.SyncIdentityVerifiedProfile, error) {
	ctx, span := cognitoSyncIdentityTracer.Start(ctx, "CognitoSyncIdentityVerifier.VerifyAndFetchProfile")
	defer span.End()
	span.SetAttributes(attribute.String("meshica.provider", "cognito"))

	if strings.TrimSpace(accessToken) == "" {
		recordCognitoSyncIdentityError(span, usecase.ErrSyncIdentityAccessTokenRequired)
		return nil, usecase.ErrSyncIdentityAccessTokenRequired
	}

	span.AddEvent("cognito.load_oidc_configuration")
	configuration, err := v.loadOIDCConfiguration(ctx)
	if err != nil {
		recordCognitoSyncIdentityError(span, err)
		return nil, err
	}

	span.AddEvent("cognito.verify_access_token")
	claims, err := v.verifyAccessToken(ctx, accessToken, configuration)
	if err != nil {
		recordCognitoSyncIdentityError(span, err)
		return nil, err
	}

	span.AddEvent("cognito.fetch_userinfo")
	userInfo, err := v.fetchUserInfo(ctx, accessToken, configuration)
	if err != nil {
		recordCognitoSyncIdentityError(span, err)
		return nil, err
	}
	if strings.TrimSpace(userInfo.Sub) != strings.TrimSpace(claims.Subject) {
		recordCognitoSyncIdentityError(span, usecase.ErrSyncIdentityUnauthenticated)
		return nil, usecase.ErrSyncIdentityUnauthenticated
	}
	if strings.TrimSpace(userInfo.Email) == "" {
		err := errors.New("userinfo email is missing")
		recordCognitoSyncIdentityError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.String("meshica.email_domain", cognitoEmailDomain(userInfo.Email)))

	return &usecase.SyncIdentityVerifiedProfile{
		AuthID: strings.TrimSpace(claims.Subject),
		Email:  strings.TrimSpace(strings.ToLower(userInfo.Email)),
		Name:   strings.TrimSpace(userInfo.Name),
	}, nil
}

func (v *CognitoSyncIdentityVerifier) loadOIDCConfiguration(ctx context.Context) (*cognitoOIDCConfiguration, error) {
	discoveryURL, err := deriveOIDCConfigurationURL(v.userPoolID)
	if err != nil {
		return nil, err
	}

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, discoveryURL, nil)
	if err != nil {
		return nil, err
	}

	res, err := v.httpClient.Do(req)
	if err != nil {
		return nil, err
	}
	defer res.Body.Close()

	if res.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("oidc configuration fetch failed: %s", res.Status)
	}

	var configuration cognitoOIDCConfiguration
	if err := json.NewDecoder(res.Body).Decode(&configuration); err != nil {
		return nil, err
	}
	if strings.TrimSpace(configuration.Issuer) == "" ||
		strings.TrimSpace(configuration.JWKSURI) == "" ||
		strings.TrimSpace(configuration.UserInfoEndpoint) == "" {
		return nil, errors.New("oidc configuration is incomplete")
	}

	return &configuration, nil
}

func (v *CognitoSyncIdentityVerifier) verifyAccessToken(ctx context.Context, accessToken string, configuration *cognitoOIDCConfiguration) (*cognitoAccessTokenClaims, error) {
	jwks, err := v.loadJWKSet(ctx, configuration.JWKSURI)
	if err != nil {
		return nil, err
	}

	claims := &cognitoAccessTokenClaims{}
	parsedToken, err := jwt.ParseWithClaims(accessToken, claims, func(token *jwt.Token) (any, error) {
		if token.Method == nil || token.Method.Alg() != jwt.SigningMethodRS256.Alg() {
			return nil, usecase.ErrSyncIdentityUnauthenticated
		}

		kid, _ := token.Header["kid"].(string)
		publicKey, err := jwks.publicKey(kid)
		if err != nil {
			return nil, usecase.ErrSyncIdentityUnauthenticated
		}
		return publicKey, nil
	}, jwt.WithIssuer(configuration.Issuer))
	if err != nil || !parsedToken.Valid {
		return nil, usecase.ErrSyncIdentityUnauthenticated
	}

	if strings.TrimSpace(claims.TokenUse) != "access" {
		return nil, usecase.ErrSyncIdentityUnauthenticated
	}
	if v.clientID != "" && strings.TrimSpace(claims.ClientID) != v.clientID {
		return nil, usecase.ErrSyncIdentityUnauthenticated
	}
	if strings.TrimSpace(claims.Subject) == "" {
		return nil, usecase.ErrSyncIdentityUnauthenticated
	}

	return claims, nil
}

func (v *CognitoSyncIdentityVerifier) fetchUserInfo(ctx context.Context, accessToken string, configuration *cognitoOIDCConfiguration) (*cognitoUserInfo, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, configuration.UserInfoEndpoint, nil)
	if err != nil {
		return nil, err
	}
	req.Header.Set("Authorization", "Bearer "+accessToken)

	res, err := v.httpClient.Do(req)
	if err != nil {
		return nil, err
	}
	defer res.Body.Close()

	if res.StatusCode == http.StatusUnauthorized {
		return nil, usecase.ErrSyncIdentityUnauthenticated
	}
	if res.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("userinfo fetch failed: %s", res.Status)
	}

	var userInfo cognitoUserInfo
	if err := json.NewDecoder(res.Body).Decode(&userInfo); err != nil {
		return nil, err
	}
	return &userInfo, nil
}

func (v *CognitoSyncIdentityVerifier) loadJWKSet(ctx context.Context, jwksURI string) (*cognitoJWKSet, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, jwksURI, nil)
	if err != nil {
		return nil, err
	}

	res, err := v.httpClient.Do(req)
	if err != nil {
		return nil, err
	}
	defer res.Body.Close()

	if res.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("jwks fetch failed: %s", res.Status)
	}

	var jwks cognitoJWKSet
	if err := json.NewDecoder(res.Body).Decode(&jwks); err != nil {
		return nil, err
	}
	return &jwks, nil
}

func (s *cognitoJWKSet) publicKey(kid string) (*rsa.PublicKey, error) {
	for _, key := range s.Keys {
		if key.Kid != kid || key.Kty != "RSA" {
			continue
		}

		modulusBytes, err := base64.RawURLEncoding.DecodeString(key.N)
		if err != nil {
			return nil, err
		}
		exponentBytes, err := base64.RawURLEncoding.DecodeString(key.E)
		if err != nil {
			return nil, err
		}

		exponent := 0
		for _, b := range exponentBytes {
			exponent = exponent<<8 + int(b)
		}

		return &rsa.PublicKey{
			N: new(big.Int).SetBytes(modulusBytes),
			E: exponent,
		}, nil
	}

	return nil, errors.New("jwk key not found")
}

func deriveOIDCConfigurationURL(userPoolID string) (string, error) {
	normalizedUserPoolID := strings.TrimSpace(userPoolID)
	region, _, found := strings.Cut(normalizedUserPoolID, "_")
	if !found || region == "" || normalizedUserPoolID == "" {
		return "", errors.New("cognito user pool id is invalid")
	}

	discoveryURL := &url.URL{
		Scheme: "https",
		Host:   fmt.Sprintf("cognito-idp.%s.amazonaws.com", region),
		Path:   fmt.Sprintf("/%s/.well-known/openid-configuration", normalizedUserPoolID),
	}
	return discoveryURL.String(), nil
}

func recordCognitoSyncIdentityError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func cognitoEmailDomain(email string) string {
	_, domain, ok := strings.Cut(strings.ToLower(strings.TrimSpace(email)), "@")
	if !ok {
		return ""
	}
	return domain
}
