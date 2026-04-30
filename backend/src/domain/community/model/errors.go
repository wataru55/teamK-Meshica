package model

import "errors"

var (
	ErrUserProfileNotFound       = errors.New("user profile not found")
	ErrUserNotFound              = errors.New("user not found")
	ErrInactiveUserProfileUpdate = errors.New("inactive user cannot update profile")
	ErrUserProfileForbidden      = errors.New("user profile access is forbidden")

	ErrTagNotFound           = errors.New("tag not found")
	ErrTooManyUserTags       = errors.New("too many tags for a user")
	ErrDuplicateUserTag      = errors.New("duplicate tag for a user")
	ErrInactiveUserTagUpdate = errors.New("inactive user cannot update tags")
)
