package model

import "time"

type BuddyInviteID struct {
	value string
}

func NewBuddyInviteID(value string) BuddyInviteID {
	return BuddyInviteID{value: value}
}

func (id BuddyInviteID) Value() string {
	return id.value
}

type BuddyInvite struct {
	id          BuddyInviteID
	code        string
	ownerUserID UserID
	expiresAt   time.Time
	consumedAt  *time.Time
}

func NewBuddyInvite(
	id BuddyInviteID,
	code string,
	ownerUserID UserID,
	expiresAt time.Time,
	consumedAt *time.Time,
) *BuddyInvite {
	return &BuddyInvite{
		id:          id,
		code:        code,
		ownerUserID: ownerUserID,
		expiresAt:   expiresAt,
		consumedAt:  consumedAt,
	}
}

func (i *BuddyInvite) ID() BuddyInviteID {
	return i.id
}

func (i *BuddyInvite) Code() string {
	return i.code
}

func (i *BuddyInvite) OwnerUserID() UserID {
	return i.ownerUserID
}

func (i *BuddyInvite) ExpiresAt() time.Time {
	return i.expiresAt
}

func (i *BuddyInvite) ConsumedAt() *time.Time {
	return i.consumedAt
}

func (i *BuddyInvite) IsExpired(now time.Time) bool {
	return !i.expiresAt.After(now)
}

func (i *BuddyInvite) IsConsumed() bool {
	return i.consumedAt != nil
}
