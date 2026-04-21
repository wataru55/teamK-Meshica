package model

import "unicode/utf8"

const (
	userNameMinLength = 1
	userNameMaxLength = 50
)

type UserName struct {
	value string
}

func NewUserName(value string) (UserName, error) {
	length := utf8.RuneCountInString(value)
	if length < userNameMinLength || length > userNameMaxLength {
		return UserName{}, ErrInvalidUserName
	}

	return UserName{value: value}, nil
}

func (n UserName) Value() string {
	return n.value
}
