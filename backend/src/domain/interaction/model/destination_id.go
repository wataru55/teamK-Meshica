package model

type DestinationID struct {
	value string
}

func NewDestinationID(value string) DestinationID {
	return DestinationID{value: value}
}

func (id DestinationID) Value() string {
	return id.value
}
