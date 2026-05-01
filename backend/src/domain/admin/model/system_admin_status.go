package model

type SystemAdminStatus struct {
	value bool
}

func NewSystemAdminStatus(value bool) SystemAdminStatus {
	return SystemAdminStatus{value: value}
}

func (s SystemAdminStatus) Value() bool {
	return s.value
}

func (s SystemAdminStatus) IsSystemAdmin() bool {
	return s.value
}
