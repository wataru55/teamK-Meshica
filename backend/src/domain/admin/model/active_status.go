package model

type ActiveStatus struct {
	value bool
}

func NewActiveStatus(value bool) ActiveStatus {
	return ActiveStatus{value: value}
}

func (s ActiveStatus) Value() bool {
	return s.value
}

func (s ActiveStatus) IsActive() bool {
	return s.value
}
