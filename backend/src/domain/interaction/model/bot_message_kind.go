package model

type BotMessageKind struct {
	value string
}

const (
	BotMessageKindAccepted           = "accepted"
	BotMessageKindSucceededSummary   = "succeeded_summary"
	BotMessageKindDestinationURL     = "destination_url"
	BotMessageKindNoDestinationFound = "no_destination_found"
	BotMessageKindRateLimited        = "rate_limited"
	BotMessageKindFailed             = "failed"
)

func NewBotMessageKind(value string) (BotMessageKind, error) {
	switch value {
	case BotMessageKindAccepted,
		BotMessageKindSucceededSummary,
		BotMessageKindDestinationURL,
		BotMessageKindNoDestinationFound,
		BotMessageKindRateLimited,
		BotMessageKindFailed:
		return BotMessageKind{value: value}, nil
	default:
		return BotMessageKind{}, ErrInvalidBotMessageKind
	}
}

func (k BotMessageKind) Value() string {
	return k.value
}
