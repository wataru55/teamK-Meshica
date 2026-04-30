package model

type Tag struct {
	id       TagID
	name     TagName
	isActive ActiveStatus
}

func NewTag(
	id TagID,
	name TagName,
	isActive ActiveStatus,
) *Tag {
	return &Tag{
		id:       id,
		name:     name,
		isActive: isActive,
	}
}

func (t *Tag) ID() TagID {
	return t.id
}

func (t *Tag) Name() TagName {
	return t.name
}

func (t *Tag) IsActive() ActiveStatus {
	return t.isActive
}
