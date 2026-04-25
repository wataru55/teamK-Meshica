package model

import (
	"errors"
	"strings"
)

type UserID struct {
	value string
}

func NewUserID(value string) (UserID, error) {
	value = strings.TrimSpace(value)
	if value == "" {
		return UserID{}, errors.New("user id is required")
	}
	if len(value) > 255 {
		return UserID{}, errors.New("user id must be 255 characters or less")
	}

	return UserID{value: value}, nil
}

func (id UserID) Value() string {
	return id.value
}

func (id UserID) Equal(other UserID) bool {
	return id.value == other.value
}
