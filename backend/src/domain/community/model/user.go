package model

const maxUserTags = 5

type User struct {
	id             UserID
	organizationID OrganizationID
	name           UserName
	email          Email
	avatarPath     *AvatarPath
	isActive       ActiveStatus
	bio            *UserBio
	tagIDs         []TagID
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
	return NewUserWithTags(id, organizationID, name, email, avatarPath, isActive, bio, nil)
}

func NewUserWithTags(
	id UserID,
	organizationID OrganizationID,
	name UserName,
	email Email,
	avatarPath *AvatarPath,
	isActive ActiveStatus,
	bio *UserBio,
	tagIDs []TagID,
) *User {
	return &User{
		id:             id,
		organizationID: organizationID,
		name:           name,
		email:          email,
		avatarPath:     avatarPath,
		isActive:       isActive,
		bio:            bio,
		tagIDs:         copyTagIDs(tagIDs),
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

func (u *User) TagIDs() []TagID {
	return copyTagIDs(u.tagIDs)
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

// ReplaceTags replaces the user tags with the provided IDs.
// Caller (usecase) must ensure all IDs exist in the master.
func (u *User) ReplaceTags(tagIDs []TagID) error {
	if !u.isActive.Value() {
		return ErrInactiveUserTagUpdate
	}
	if len(tagIDs) > maxUserTags {
		return ErrTooManyUserTags
	}
	if hasDuplicateTagIDs(tagIDs) {
		return ErrDuplicateUserTag
	}

	u.tagIDs = copyTagIDs(tagIDs)
	return nil
}

func copyTagIDs(src []TagID) []TagID {
	if len(src) == 0 {
		return []TagID{}
	}
	dst := make([]TagID, len(src))
	copy(dst, src)
	return dst
}

func hasDuplicateTagIDs(ids []TagID) bool {
	seen := make(map[string]struct{}, len(ids))
	for _, id := range ids {
		if _, ok := seen[id.Value()]; ok {
			return true
		}
		seen[id.Value()] = struct{}{}
	}
	return false
}
