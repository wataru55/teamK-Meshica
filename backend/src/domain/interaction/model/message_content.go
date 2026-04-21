package model

import "unicode/utf8"

const (
	messageContentMinLength = 1
	messageContentMaxLength = 2000
)

type MessageContent struct {
	value string
}

func NewMessageContent(value string) (MessageContent, error) {
	length := utf8.RuneCountInString(value)
	if length < messageContentMinLength || length > messageContentMaxLength {
		return MessageContent{}, ErrInvalidMessageContent
	}

	return MessageContent{value: value}, nil
}

func (c MessageContent) Value() string {
	return c.value
}
