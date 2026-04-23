package model

import "sort"

type Buddy struct {
	id      BuddyID
	userIDs [2]UserID
}

func NewBuddy(id BuddyID, userIDs []UserID) (*Buddy, error) {
	if len(userIDs) != 2 {
		return nil, ErrInvalidBuddyMemberCount
	}
	if userIDs[0] == userIDs[1] {
		return nil, ErrDuplicatedBuddyMember
	}

	sorted := append([]UserID(nil), userIDs...)
	sort.Slice(sorted, func(i, j int) bool {
		return sorted[i].Value() < sorted[j].Value()
	})

	return &Buddy{
		id:      id,
		userIDs: [2]UserID{sorted[0], sorted[1]},
	}, nil
}

func (b *Buddy) ID() BuddyID {
	return b.id
}

func (b *Buddy) UserIDs() []UserID {
	return []UserID{b.userIDs[0], b.userIDs[1]}
}

func (b *Buddy) HasUser(userID UserID) bool {
	return b.userIDs[0] == userID || b.userIDs[1] == userID
}

func (b *Buddy) BuddyUserIDOf(userID UserID) (UserID, error) {
	switch userID {
	case b.userIDs[0]:
		return b.userIDs[1], nil
	case b.userIDs[1]:
		return b.userIDs[0], nil
	default:
		return UserID{}, ErrUserNotInBuddy
	}
}
