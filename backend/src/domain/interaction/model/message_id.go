package model

type MessageID struct {
	value string
}

func NewMessageID(value string) MessageID {
	return MessageID{value: value}
}

func (id MessageID) Value() string {
	return id.value
}
