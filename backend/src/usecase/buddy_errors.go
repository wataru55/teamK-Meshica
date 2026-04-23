package usecase

import "errors"

var (
	ErrBuddyAlreadyExists                   = errors.New("buddy already exists")
	ErrBuddyOperationNotAllowedWhileWaiting = errors.New("buddy operation is not allowed while waiting")
)
