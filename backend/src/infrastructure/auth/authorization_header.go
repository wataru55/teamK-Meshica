package auth

import (
	"errors"
	"strings"
)

type AuthorizationHeader struct {
	value string
}

func NewAuthorizationHeader(value string) AuthorizationHeader {
	return AuthorizationHeader{
		value: strings.TrimSpace(value),
	}
}

func (h AuthorizationHeader) BearerToken() (BearerToken, error) {
	if h.value == "" {
		return BearerToken{}, nil
	}

	const bearerPrefix = "Bearer "
	if !strings.HasPrefix(h.value, bearerPrefix) {
		return BearerToken{}, errors.New("authorization header must use bearer token")
	}

	return NewBearerToken(strings.TrimSpace(strings.TrimPrefix(h.value, bearerPrefix)))
}
