package model

type Bot struct {
	id   BotID
	name UserName
}

func NewBot(id BotID, name UserName) Bot {
	return Bot{
		id:   id,
		name: name,
	}
}

func (b Bot) ID() BotID {
	return b.id
}

func (b Bot) Name() UserName {
	return b.name
}
