package model

type Party struct {
	id     PartyID
	status PartyStatus
	users  []User
}

func NewParty(id PartyID, status PartyStatus) *Party {
	return &Party{
		id:     id,
		status: status,
		users:  []User{},
	}
}

func (p *Party) ID() PartyID {
	return p.id
}

func (p *Party) Status() PartyStatus {
	return p.status
}

func (p *Party) ChangePartyStatus(status PartyStatus) {
	p.status = status
}

func (p *Party) Users() []User {
	users := make([]User, len(p.users))
	copy(users, p.users)

	return users
}

func (p *Party) AddUser(user User) error {
	for _, existingUser := range p.users {
		if existingUser.ID() == user.ID() {
			return ErrUserAlreadyInParty
		}
	}

	if len(p.users) > 0 && p.users[0].OrganizationID() != user.OrganizationID() {
		return ErrUserFromDifferentOrganization
	}

	// TODO:最大人数の制約

	p.users = append(p.users, user)

	return nil
}
