package model

type BotMessagePlan struct {
	kind         BotMessageKind
	destinations []Destination
}

func NewBotMessagePlan(kind BotMessageKind, destinations []Destination) BotMessagePlan {
	destinationsCopy := make([]Destination, len(destinations))
	copy(destinationsCopy, destinations)

	return BotMessagePlan{
		kind:         kind,
		destinations: destinationsCopy,
	}
}

func (p BotMessagePlan) Kind() BotMessageKind {
	return p.kind
}

func (p BotMessagePlan) Destinations() []Destination {
	destinationsCopy := make([]Destination, len(p.destinations))
	copy(destinationsCopy, p.destinations)
	return destinationsCopy
}
