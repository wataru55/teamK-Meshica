package model

import "sort"

type Party struct {
	id              PartyID
	status          PartyStatus
	createdAtUnixMs int64
	updatedAtUnixMs int64
	users           map[UserID]User
}

func NewParty(id PartyID, status PartyStatus, createdAtUnixMs int64, updatedAtUnixMs int64, users []User) (*Party, error) {
	userMap := make(map[UserID]User, len(users))
	for _, user := range users {
		if _, exists := userMap[user.ID()]; exists {
			return nil, ErrUserAlreadyInParty
		}
		userMap[user.ID()] = user
	}

	return &Party{
		id:              id,
		status:          status,
		createdAtUnixMs: createdAtUnixMs,
		updatedAtUnixMs: updatedAtUnixMs,
		users:           userMap,
	}, nil
}

func (p *Party) ID() PartyID {
	return p.id
}

func (p *Party) Status() PartyStatus {
	return p.status
}

func (p *Party) CreatedAtUnixMs() int64 {
	return p.createdAtUnixMs
}

func (p *Party) UpdatedAtUnixMs() int64 {
	return p.updatedAtUnixMs
}

func (p *Party) Users() []User {
	userIDs := make([]UserID, 0, len(p.users))
	for userID := range p.users {
		userIDs = append(userIDs, userID)
	}
	sort.Slice(userIDs, func(i, j int) bool {
		return userIDs[i].Value() < userIDs[j].Value()
	})

	users := make([]User, 0, len(p.users))
	for _, userID := range userIDs {
		users = append(users, p.users[userID])
	}
	return users
}

func (p *Party) HasUser(userID UserID) bool {
	_, exists := p.users[userID]
	return exists
}

func (p *Party) AssertCanViewParticipants(userID UserID) error {
	if p.HasUser(userID) {
		return nil
	}
	return ErrUserNotInParty
}

func (p *Party) ListParticipants(requesterID UserID) ([]User, error) {
	if err := p.AssertCanViewParticipants(requesterID); err != nil {
		return nil, err
	}

	return p.Users(), nil
}

func (p *Party) AssertCanReadMessages(userID UserID) error {
	if p.HasUser(userID) {
		return nil
	}
	return ErrUserNotInParty
}

func (p *Party) AssertCanSendMessage(userID UserID) error {
	if p.HasUser(userID) {
		return nil
	}
	return ErrUserNotInParty
}

func (p *Party) SendMessage(
	messageID MessageID,
	senderID UserID,
	content *MessageContent,
	createdAtUnixMs int64,
	updatedAtUnixMs int64,
) (*Message, error) {
	if err := p.AssertCanSendMessage(senderID); err != nil {
		return nil, err
	}

	return NewMessage(
		messageID,
		p.id,
		senderID,
		content,
		createdAtUnixMs,
		updatedAtUnixMs,
	), nil
}
