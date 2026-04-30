package model

const (
	tagNameMinLength = 1
	tagNameMaxLength = 30
)

type TagName struct {
	value string
}

func NewTagName(value string) (TagName, error) {
	if err := validateStringLength(value, tagNameMinLength, tagNameMaxLength, "タグ名"); err != nil {
		return TagName{}, err
	}

	return TagName{value: value}, nil
}

func (n TagName) Value() string {
	return n.value
}
