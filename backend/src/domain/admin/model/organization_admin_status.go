package model

type OrganizationAdminStatus struct {
	value bool
}

func NewOrganizationAdminStatus(value bool) OrganizationAdminStatus {
	return OrganizationAdminStatus{value: value}
}

func (s OrganizationAdminStatus) Value() bool {
	return s.value
}

func (s OrganizationAdminStatus) IsOrganizationAdmin() bool {
	return s.value
}
