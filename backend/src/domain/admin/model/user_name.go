package model

const (
	userNameMinLength = 1
	userNameMaxLength = 50
)

type UserName struct {
	value string
}

func NewUserName(value string) (UserName, error) {
	if err := validateStringLength(value, userNameMinLength, userNameMaxLength, "ユーザー名"); err != nil {
		return UserName{}, err
	}

	return UserName{value: value}, nil
}

func (n UserName) Value() string {
	return n.value
}
