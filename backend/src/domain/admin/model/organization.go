package model

type Organization struct {
	id   OrganizationID
	name OrganizationName
}

func NewOrganization(id OrganizationID, name OrganizationName) *Organization {
	return &Organization{
		id:   id,
		name: name,
	}
}

func (o *Organization) ID() OrganizationID {
	return o.id
}

func (o *Organization) Name() OrganizationName {
	return o.name
}
