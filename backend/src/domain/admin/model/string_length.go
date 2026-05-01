package model

import (
	"errors"
	"strconv"
	"unicode/utf8"
)

func validateStringLength(value string, min int, max int, fieldName string) error {
	length := utf8.RuneCountInString(value)

	if length < min {
		return errors.New(fieldName + "は" + strconv.Itoa(min) + "文字以上で入力してください")
	}

	if length > max {
		return errors.New(fieldName + "は" + strconv.Itoa(max) + "文字以内で入力してください")
	}

	return nil
}
