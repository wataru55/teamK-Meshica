package model

import (
	"errors"
	"strings"
)

type TagID struct {
	value string
}

func NewTagID(value string) (TagID, error) {
	value = strings.TrimSpace(value)
	if value == "" {
		return TagID{}, errors.New("tag id is required")
	}
	if len(value) > 255 {
		return TagID{}, errors.New("tag id must be 255 characters or less")
	}

	return TagID{value: value}, nil
}

func (id TagID) Value() string {
	return id.value
}

func (id TagID) Equal(other TagID) bool {
	return id.value == other.value
}
