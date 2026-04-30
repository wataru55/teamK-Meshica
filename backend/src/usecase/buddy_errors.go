package usecase

import "errors"

var (
	ErrBuddyAlreadyExists                   = errors.New("buddy already exists")
	ErrBuddyOperationNotAllowedWhileWaiting = errors.New("buddy operation is not allowed while waiting")
	ErrBuddyInviteCodeRequired              = errors.New("buddy invite code is required")
	ErrInvalidBuddyInviteCode               = errors.New("invalid buddy invite code")
	ErrExpiredBuddyInviteCode               = errors.New("expired buddy invite code")
	ErrConsumedBuddyInviteCode              = errors.New("consumed buddy invite code")
	ErrSelfBuddyInviteCode                  = errors.New("self buddy invite code")
	ErrInvalidUserLocation                  = errors.New("invalid user location")
	ErrBuddyLocationRequired                = errors.New("buddy location is required")
	ErrBuddyLocationTooFar                  = errors.New("buddy location is too far")
)
