package model

type User struct {
	id                UserID
	organizationID    OrganizationID
	matchMakingStatus MatchMakingStatus
	isActive          bool
}

func NewUser(
	id UserID,
	organizationID OrganizationID,
	matchMakingStatus MatchMakingStatus,
	isActive bool,
) User {
	return User{
		id:                id,
		organizationID:    organizationID,
		matchMakingStatus: matchMakingStatus,
		isActive:          isActive,
	}
}

func (u User) ID() UserID {
	return u.id
}

func (u User) OrganizationID() OrganizationID {
	return u.organizationID
}

func (u User) MatchMakingStatus() MatchMakingStatus {
	return u.matchMakingStatus
}

func (u User) IsActive() bool {
	return u.isActive
}

func (u *User) ChangeMatchMakingStatus(status MatchMakingStatus) {
	u.matchMakingStatus = status
}
