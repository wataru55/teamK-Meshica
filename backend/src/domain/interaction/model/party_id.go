package model

type PartyID struct {
	value string
}

func NewPartyID(value string) PartyID {
	return PartyID{value: value}
}

func (id PartyID) Value() string {
	return id.value
}
