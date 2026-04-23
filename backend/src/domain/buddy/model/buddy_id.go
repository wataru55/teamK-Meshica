package model

type BuddyID struct {
	value string
}

func NewBuddyID(value string) BuddyID {
	return BuddyID{value: value}
}

func (id BuddyID) Value() string {
	return id.value
}
