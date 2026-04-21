package model

const (
	MatchMakingStatusNone    = "none"
	MatchMakingStatusWaiting = "waiting"
	MatchMakingStatusMatched = "matched"
)

type MatchMakingStatus struct {
	value string
}

func NewMatchMakingStatus(value string) (MatchMakingStatus, error) {
	status := MatchMakingStatus{value: value}
	if !status.IsValid() {
		return MatchMakingStatus{}, ErrInvalidMatchMakingStatus
	}

	return status, nil
}

func (s MatchMakingStatus) Value() string {
	return s.value
}

func (s MatchMakingStatus) IsValid() bool {
	switch s.value {
	case MatchMakingStatusNone, MatchMakingStatusWaiting, MatchMakingStatusMatched:
		return true
	default:
		return false
	}
}
