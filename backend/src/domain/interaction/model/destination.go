package model

type Destination struct {
	id   DestinationID
	name string
	url  string
}

func NewDestination(id DestinationID, name string, url string) Destination {
	return Destination{
		id:   id,
		name: name,
		url:  url,
	}
}

func (d Destination) ID() DestinationID {
	return d.id
}

func (d Destination) Name() string {
	return d.name
}

func (d Destination) URL() string {
	return d.url
}
