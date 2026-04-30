package model

type Destination struct {
	name string
	url  string
}

func NewDestination(name string, url string) Destination {
	return Destination{
		name: name,
		url:  url,
	}
}

func (d Destination) Name() string {
	return d.name
}

func (d Destination) URL() string {
	return d.url
}
