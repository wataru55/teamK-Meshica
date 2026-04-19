package auth

import (
	"errors"
	"net/http"
	"strings"

	"github.com/golang-jwt/jwt/v5"
)

var ErrJWTVerifierNotConfigured = errors.New("jwt verifier is not configured")

type JWTVerifier struct {
	secret   []byte
	issuer   string
	audience string
}

type verifiedClaims struct {
	jwt.RegisteredClaims
}

func NewJWTVerifier(secret, issuer, audience string) (*JWTVerifier, error) {
	if strings.TrimSpace(secret) == "" {
		return nil, ErrJWTVerifierNotConfigured
	}

	return &JWTVerifier{
		secret:   []byte(secret),
		issuer:   strings.TrimSpace(issuer),
		audience: strings.TrimSpace(audience),
	}, nil
}

func (v *JWTVerifier) Resolve(header http.Header) (string, error) {
	authorizationHeader := NewAuthorizationHeader(header.Get("Authorization"))

	bearerToken, err := authorizationHeader.BearerToken()
	if err != nil {
		return "", err
	}

	return v.VerifySubject(bearerToken)
}

func (v *JWTVerifier) VerifySubject(token BearerToken) (string, error) {
	if token.IsZero() {
		return "", nil
	}

	options := []jwt.ParserOption{
		jwt.WithValidMethods([]string{jwt.SigningMethodHS256.Alg()}),
	}
	if v.issuer != "" {
		options = append(options, jwt.WithIssuer(v.issuer))
	}
	if v.audience != "" {
		options = append(options, jwt.WithAudience(v.audience))
	}

	claims := &verifiedClaims{}
	parsedToken, err := jwt.ParseWithClaims(token.value, claims, func(parsedToken *jwt.Token) (any, error) {
		if parsedToken.Method != jwt.SigningMethodHS256 {
			return nil, errors.New("unexpected signing method")
		}
		return v.secret, nil
	}, options...)
	if err != nil {
		return "", err
	}
	if !parsedToken.Valid {
		return "", errors.New("invalid token")
	}

	return strings.TrimSpace(claims.Subject), nil
}
