package auth

import (
	"errors"
	"testing"
	"time"

	"github.com/golang-jwt/jwt/v5"
)

func TestNewJWTVerifier(t *testing.T) {
	t.Parallel()

	_, err := NewJWTVerifier("", "meshica-backend", "meshica-mobile")
	if !errors.Is(err, ErrJWTVerifierNotConfigured) {
		t.Fatalf("expected ErrJWTVerifierNotConfigured, got %v", err)
	}

	verifier, err := NewJWTVerifier("test-secret", "meshica-backend", "meshica-mobile")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if verifier == nil {
		t.Fatal("expected verifier, got nil")
	}
}

func TestJWTVerifierVerifySubject(t *testing.T) {
	t.Parallel()

	verifier, err := NewJWTVerifier("test-secret", "meshica-backend", "meshica-mobile")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	tests := []struct {
		name      string
		token     string
		wantValue string
		wantErr   bool
	}{
		{
			name:      "empty token",
			token:     "",
			wantValue: "",
		},
		{
			name:      "valid signed token",
			token:     newSignedToken(t, "test-secret", "meshica-backend", "meshica-mobile", "user-1", time.Time{}),
			wantValue: "user-1",
		},
		{
			name:    "invalid signature",
			token:   newSignedToken(t, "wrong-secret", "meshica-backend", "meshica-mobile", "user-1", time.Time{}),
			wantErr: true,
		},
		{
			name:    "invalid issuer",
			token:   newSignedToken(t, "test-secret", "wrong-issuer", "meshica-mobile", "user-1", time.Time{}),
			wantErr: true,
		},
		{
			name:    "invalid audience",
			token:   newSignedToken(t, "test-secret", "meshica-backend", "wrong-audience", "user-1", time.Time{}),
			wantErr: true,
		},
		{
			name:    "expired token",
			token:   newSignedToken(t, "test-secret", "meshica-backend", "meshica-mobile", "user-1", time.Now().Add(-time.Hour)),
			wantErr: true,
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			bearerToken, err := NewBearerToken(tt.token)
			if err != nil {
				t.Fatalf("unexpected token constructor error: %v", err)
			}

			got, err := verifier.VerifySubject(bearerToken)
			if tt.wantErr {
				if err == nil {
					t.Fatal("expected error, got nil")
				}
				return
			}
			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got != tt.wantValue {
				t.Fatalf("expected %q, got %q", tt.wantValue, got)
			}
		})
	}
}

func newSignedToken(t *testing.T, secret, issuer, audience, subject string, expiresAt time.Time) string {
	t.Helper()

	claims := jwt.RegisteredClaims{
		Subject:  subject,
		Issuer:   issuer,
		Audience: []string{audience},
	}
	if !expiresAt.IsZero() {
		claims.ExpiresAt = jwt.NewNumericDate(expiresAt)
	}

	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	signed, err := token.SignedString([]byte(secret))
	if err != nil {
		t.Fatalf("unexpected signing error: %v", err)
	}

	return signed
}
