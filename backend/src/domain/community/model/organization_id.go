package model

type OrganizationID struct {
	value string
}

func NewOrganizationID(value string) OrganizationID {
	return OrganizationID{value: value}
}

func (id OrganizationID) Value() string {
	return id.value
}

func (id OrganizationID) Equal(other OrganizationID) bool {
	return id.value == other.value
}
