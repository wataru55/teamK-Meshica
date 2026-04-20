package model

type User struct {
	id             UserID
	organizationID OrganizationID
	name           UserName
	email          Email
	avatarPath     *AvatarPath
	isActive       ActiveStatus
	bio            *UserBio
}

func NewUser(
	id UserID,
	organizationID OrganizationID,
	name UserName,
	email Email,
	avatarPath *AvatarPath,
	isActive ActiveStatus,
	bio *UserBio,
) *User {
	return &User{
		id:             id,
		organizationID: organizationID,
		name:           name,
		email:          email,
		avatarPath:     avatarPath,
		isActive:       isActive,
		bio:            bio,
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

func (u *User) AvatarPath() *AvatarPath {
	return u.avatarPath
}

func (u *User) IsActive() ActiveStatus {
	return u.isActive
}

func (u *User) Bio() *UserBio {
	return u.bio
}

func (u *User) UpdateProfile(name *UserName, bio *UserBio, avatarPath *AvatarPath) error {
	if !u.isActive.Value() {
		return ErrInactiveUserProfileUpdate
	}

	if name != nil {
		u.name = *name
	}
	if bio != nil {
		u.bio = bio
	}
	if avatarPath != nil {
		u.avatarPath = avatarPath
	}

	return nil
}
