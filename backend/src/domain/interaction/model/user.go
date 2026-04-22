package model

type User struct {
	id         UserID
	name       UserName
	avatarPath *AvatarPath
}

func NewUser(id UserID, name UserName, avatarPath *AvatarPath) User {
	return User{
		id:         id,
		name:       name,
		avatarPath: avatarPath,
	}
}

func (u User) ID() UserID {
	return u.id
}

func (u User) Name() UserName {
	return u.name
}

func (u User) AvatarPath() *AvatarPath {
	return u.avatarPath
}
