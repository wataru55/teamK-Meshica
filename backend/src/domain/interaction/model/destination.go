package model

type Destination struct {
	id        DestinationID
	name      string
	latitude  float64
	longitude float64
	url       string
	imageURL  *string
}

func NewDestination(id DestinationID, name string, latitude float64, longitude float64, url string, imageURL *string) Destination {
	return Destination{
		id:        id,
		name:      name,
		latitude:  latitude,
		longitude: longitude,
		url:       url,
		imageURL:  cloneDestinationStringPtr(imageURL),
	}
}

func (d Destination) ID() DestinationID {
	return d.id
}

func (d Destination) Name() string {
	return d.name
}

func (d Destination) Latitude() float64 {
	return d.latitude
}

func (d Destination) Longitude() float64 {
	return d.longitude
}

func (d Destination) URL() string {
	return d.url
}

func (d Destination) ImageURL() *string {
	return cloneDestinationStringPtr(d.imageURL)
}

func cloneDestinationStringPtr(value *string) *string {
	if value == nil {
		return nil
	}
	cloned := *value
	return &cloned
}
