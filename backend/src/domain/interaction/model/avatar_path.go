package model

import "unicode/utf8"

const (
	avatarPathMinLength = 1
	avatarPathMaxLength = 2048
)

type AvatarPath struct {
	value string
}

func NewAvatarPath(value string) (AvatarPath, error) {
	length := utf8.RuneCountInString(value)
	if length < avatarPathMinLength || length > avatarPathMaxLength {
		return AvatarPath{}, ErrInvalidAvatarPath
	}

	return AvatarPath{value: value}, nil
}

func (p AvatarPath) Value() string {
	return p.value
}
