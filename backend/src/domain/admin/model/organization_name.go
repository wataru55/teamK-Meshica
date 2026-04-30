package model

const (
	organizationNameMinLength = 1
	organizationNameMaxLength = 100
)

type OrganizationName struct {
	value string
}

func NewOrganizationName(value string) (OrganizationName, error) {
	if err := validateStringLength(value, organizationNameMinLength, organizationNameMaxLength, "組織名"); err != nil {
		return OrganizationName{}, err
	}

	return OrganizationName{value: value}, nil
}

func (n OrganizationName) Value() string {
	return n.value
}
