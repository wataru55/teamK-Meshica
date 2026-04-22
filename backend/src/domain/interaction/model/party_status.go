package model

const (
	PartyStatusWaiting  = "waiting"
	PartyStatusActive   = "active"
	PartyStatusArchive  = "archive"
	PartyStatusCanceled = "canceled"
)

type PartyStatus struct {
	value string
}

func NewPartyStatus(value string) (PartyStatus, error) {
	status := PartyStatus{value: value}
	if !status.IsValid() {
		return PartyStatus{}, ErrInvalidPartyStatus
	}

	return status, nil
}

func (s PartyStatus) Value() string {
	return s.value
}

func (s PartyStatus) IsValid() bool {
	switch s.value {
	case PartyStatusWaiting, PartyStatusActive, PartyStatusArchive, PartyStatusCanceled:
		return true
	default:
		return false
	}
}
