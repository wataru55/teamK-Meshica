package handler

import (
	"errors"
	"strings"
)

type authHeader string

func (h authHeader) bearerToken() (string, error) {
	value := strings.TrimSpace(string(h))
	if value == "" {
		return "", errors.New("authorization header is required")
	}
	if !strings.HasPrefix(strings.ToLower(value), "bearer ") {
		return "", errors.New("authorization header must use bearer token")
	}

	token := strings.TrimSpace(value[len("Bearer "):])
	if token == "" {
		return "", errors.New("authorization token is required")
	}
	return token, nil
}
