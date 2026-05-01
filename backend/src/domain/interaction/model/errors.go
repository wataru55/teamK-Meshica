package model

import "errors"

var (
	ErrPartyNotFound                                    = errors.New("party not found")
	ErrInvalidPartyStatus                               = errors.New("invalid party status")
	ErrUserAlreadyInParty                               = errors.New("user already in party")
	ErrUserNotInParty                                   = errors.New("user not in party")
	ErrInvalidMessageContent                            = errors.New("invalid message content")
	ErrInvalidUserName                                  = errors.New("invalid user name")
	ErrInvalidAvatarPath                                = errors.New("invalid avatar path")
	ErrInvalidDestinationRecommendationOutcome          = errors.New("invalid destination recommendation outcome")
	ErrInvalidBotMessageKind                            = errors.New("invalid bot message kind")
	ErrInvalidDestinationRecommendationRequestCount     = errors.New("invalid destination recommendation request count")
	ErrInvalidDestinationRecommendationRequestStatus    = errors.New("invalid destination recommendation request status")
	ErrInvalidDestinationRecommendationDestinations     = errors.New("invalid destination recommendation destinations")
	ErrDestinationRecommendationRateLimited             = errors.New("destination recommendation is rate limited")
	ErrDestinationRecommendationRequestLimitExceeded    = errors.New("destination recommendation request limit exceeded")
	ErrDestinationRecommendationRequestAlreadyExists    = errors.New("destination recommendation request already exists")
	ErrDestinationRecommendationRequestNotFound         = errors.New("destination recommendation request not found")
	ErrDestinationRecommendationRequestAlreadyCompleted = errors.New("destination recommendation request already completed")
	ErrDestinationAlreadyRecommended                    = errors.New("destination already recommended")
)
