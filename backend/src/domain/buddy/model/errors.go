package model

import "errors"

var (
	ErrBuddyNotFound           = errors.New("buddy not found")
	ErrInvalidBuddyMemberCount = errors.New("invalid buddy member count")
	ErrDuplicatedBuddyMember   = errors.New("duplicated buddy member")
	ErrUserNotInBuddy          = errors.New("user not in buddy")
)
