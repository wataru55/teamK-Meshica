package model

import (
	"errors"
	"net/mail"
	"strings"
)

const (
	emailMinLength = 3
	emailMaxLength = 254
)

type Email struct {
	value string
}

func NewEmail(value string) (Email, error) {
	value = strings.ToLower(strings.TrimSpace(value))

	if err := validateStringLength(value, emailMinLength, emailMaxLength, "メールアドレス"); err != nil {
		return Email{}, err
	}

	addr, err := mail.ParseAddress(value)
	if err != nil {
		return Email{}, errors.New("メールアドレスの形式が不正です")
	}

	if addr.Address != value {
		return Email{}, errors.New("メールアドレスに表示名は含められません")
	}

	return Email{value: value}, nil
}

func (e Email) Value() string {
	return e.value
}
