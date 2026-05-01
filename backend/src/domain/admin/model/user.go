package model

type User struct {
	id                  UserID
	organizationID      OrganizationID
	name                UserName
	email               Email
	isActive            ActiveStatus
	isSystemAdmin       SystemAdminStatus
	isOrganizationAdmin OrganizationAdminStatus
}

func NewUser(
	id UserID,
	organizationID OrganizationID,
	name UserName,
	email Email,
	isActive ActiveStatus,
	isSystemAdmin SystemAdminStatus,
	isOrganizationAdmin OrganizationAdminStatus,
) *User {
	return &User{
		id:                  id,
		organizationID:      organizationID,
		name:                name,
		email:               email,
		isActive:            isActive,
		isSystemAdmin:       isSystemAdmin,
		isOrganizationAdmin: isOrganizationAdmin,
	}
}

func (u *User) ID() UserID {
	return u.id
}

func (u *User) OrganizationID() OrganizationID {
	return u.organizationID
}

func (u *User) Name() UserName {
	return u.name
}

func (u *User) Email() Email {
	return u.email
}

func (u *User) IsActive() ActiveStatus {
	return u.isActive
}

func (u *User) IsSystemAdmin() SystemAdminStatus {
	return u.isSystemAdmin
}

func (u *User) IsOrganizationAdmin() OrganizationAdminStatus {
	return u.isOrganizationAdmin
}

func (u *User) UpdateActivation(isActive ActiveStatus) error {
	if u.isActive.Value() == isActive.Value() {
		return ErrUserActivationAlreadySet
	}

	u.isActive = isActive

	return nil
}
