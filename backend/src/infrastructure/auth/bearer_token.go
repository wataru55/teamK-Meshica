package auth

import (
	"encoding/base64"
	"encoding/json"
	"errors"
	"strings"
)

type BearerToken struct {
	value string
}

type jwtClaims struct {
	Subject string `json:"sub"`
}

func NewBearerToken(value string) (BearerToken, error) {
	value = strings.TrimSpace(value)
	if value == "" {
		return BearerToken{}, nil
	}

	if strings.Count(value, ".") != 2 {
		return BearerToken{}, errors.New("authorization token must be a JWT")
	}

	return BearerToken{value: value}, nil
}

func (t BearerToken) IsZero() bool {
	return t.value == ""
}

func (t BearerToken) Subject() (string, error) {
	if t.IsZero() {
		return "", nil
	}

	parts := strings.Split(t.value, ".")
	payload, err := base64.RawURLEncoding.DecodeString(parts[1])
	if err != nil {
		return "", errors.New("authorization token payload is invalid")
	}

	var claims jwtClaims
	if err := json.Unmarshal(payload, &claims); err != nil {
		return "", errors.New("authorization token payload is invalid JSON")
	}

	return strings.TrimSpace(claims.Subject), nil
}
