package model

import "errors"

var (
	ErrPartyNotFound                 = errors.New("party not found")
	ErrInvalidPartyStatus            = errors.New("invalid party status")
	ErrInvalidMatchMakingStatus      = errors.New("invalid matchmaking status")
	ErrUserAlreadyInParty            = errors.New("user already in party")
	ErrUserFromDifferentOrganization = errors.New("user belongs to a different organization")
)
