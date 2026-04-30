package model

import "errors"

var (
	ErrPartyNotFound                           = errors.New("party not found")
	ErrInvalidPartyStatus                      = errors.New("invalid party status")
	ErrUserAlreadyInParty                      = errors.New("user already in party")
	ErrUserNotInParty                          = errors.New("user not in party")
	ErrInvalidMessageContent                   = errors.New("invalid message content")
	ErrInvalidUserName                         = errors.New("invalid user name")
	ErrInvalidAvatarPath                       = errors.New("invalid avatar path")
	ErrInvalidDestinationRecommendationOutcome = errors.New("invalid destination recommendation outcome")
	ErrInvalidBotMessageKind                   = errors.New("invalid bot message kind")
)
