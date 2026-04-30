package model

type BotID struct {
	value string
}

func NewBotID(value string) BotID {
	return BotID{value: value}
}

func (id BotID) Value() string {
	return id.value
}
