package auth

import (
	"context"
	"crypto/rand"
	"crypto/rsa"
	"encoding/base64"
	"encoding/json"
	"errors"
	"math/big"
	"net/http"
	"net/http/httptest"
	"net/url"
	"testing"
	"time"

	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	"github.com/golang-jwt/jwt/v5"
)

func TestNewCognitoTokenVerifier(t *testing.T) {
	t.Parallel()

	if _, err := NewCognitoTokenVerifier(nil, "", "client-id"); !errors.Is(err, ErrCognitoTokenVerifierNotConfigured) {
		t.Fatalf("expected ErrCognitoTokenVerifierNotConfigured, got %v", err)
	}

	verifier, err := NewCognitoTokenVerifier(http.DefaultClient, "ap-northeast-1_test", "client-id")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if verifier == nil {
		t.Fatal("expected verifier, got nil")
	}
}

func TestCognitoTokenVerifierVerify(t *testing.T) {
	t.Parallel()

	privateKey, err := rsa.GenerateKey(rand.Reader, 2048)
	if err != nil {
		t.Fatalf("generate rsa key: %v", err)
	}

	const (
		userPoolID = "ap-northeast-1_AbCdEf123"
		clientID   = "meshica-mobile"
		kid        = "test-kid"
	)
	issuer := "https://cognito-idp.ap-northeast-1.amazonaws.com/" + userPoolID

	mux := http.NewServeMux()
	server := httptest.NewServer(mux)
	defer server.Close()

	discoveryPath := "/" + userPoolID + "/.well-known/openid-configuration"
	mux.HandleFunc(discoveryPath, func(w http.ResponseWriter, _ *http.Request) {
		_ = json.NewEncoder(w).Encode(map[string]string{
			"issuer":             issuer,
			"jwks_uri":           server.URL + "/jwks.json",
			"userinfo_endpoint":  server.URL + "/userinfo",
		})
	})
	mux.HandleFunc("/jwks.json", func(w http.ResponseWriter, _ *http.Request) {
		_ = json.NewEncoder(w).Encode(map[string]any{
			"keys": []map[string]string{
				{
					"kid": kid,
					"kty": "RSA",
					"use": "sig",
					"alg": "RS256",
					"n":   base64.RawURLEncoding.EncodeToString(privateKey.PublicKey.N.Bytes()),
					"e":   base64.RawURLEncoding.EncodeToString(big.NewInt(int64(privateKey.PublicKey.E)).Bytes()),
				},
			},
		})
	})

	httpClient := server.Client()
	baseURL, err := url.Parse(server.URL)
	if err != nil {
		t.Fatalf("parse server url: %v", err)
	}
	httpClient.Transport = rewriteHostTransport{
		base: httpClient.Transport,
		url:  baseURL,
	}

	verifier, err := NewCognitoTokenVerifier(httpClient, userPoolID, clientID)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	accessToken := newSignedCognitoAccessToken(t, privateKey, issuer, clientID, kid, "subject-1")
	header := http.Header{}
	header.Set("Authorization", "Bearer "+accessToken)

	token, err := verifier.Verify(context.Background(), header)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	verifiedToken, ok := token.(cognitoVerifiedToken)
	if !ok {
		t.Fatalf("unexpected token type: %T", token)
	}
	if verifiedToken.claims == nil || verifiedToken.claims.Subject != "subject-1" {
		t.Fatalf("unexpected subject: %#v", verifiedToken.claims)
	}
}

type rewriteHostTransport struct {
	base http.RoundTripper
	url  *url.URL
}

func (t rewriteHostTransport) RoundTrip(req *http.Request) (*http.Response, error) {
	cloned := req.Clone(req.Context())
	cloned.URL.Scheme = t.url.Scheme
	cloned.URL.Host = t.url.Host
	cloned.Host = t.url.Host
	return t.base.RoundTrip(cloned)
}

func newSignedCognitoAccessToken(
	t *testing.T,
	privateKey *rsa.PrivateKey,
	issuer string,
	clientID string,
	kid string,
	subject string,
) string {
	t.Helper()

	claims := cognitoAccessTokenClaims{
		TokenUse: "access",
		ClientID: clientID,
		RegisteredClaims: jwt.RegisteredClaims{
			Subject:   subject,
			Issuer:    issuer,
			ExpiresAt: jwt.NewNumericDate(time.Now().Add(time.Hour)),
			IssuedAt:  jwt.NewNumericDate(time.Now().Add(-time.Minute)),
		},
	}

	token := jwt.NewWithClaims(jwt.SigningMethodRS256, claims)
	token.Header["kid"] = kid

	signed, err := token.SignedString(privateKey)
	if err != nil {
		t.Fatalf("sign token: %v", err)
	}

	return signed
}

var _ authhandler.TokenVerifier = (*CognitoTokenVerifier)(nil)
