package model

import "errors"

var (
	ErrAdminPermissionDenied      = errors.New("admin permission denied")
	ErrAdminExecutorNotFound      = errors.New("admin executor not found")
	ErrManagedUserNotFound        = errors.New("managed user not found")
	ErrAdminOrganizationNotFound  = errors.New("admin organization not found")
	ErrUserSearchCriteriaRequired = errors.New("user search criteria is required")
	ErrUserActivationAlreadySet   = errors.New("user activation is already set")
)
