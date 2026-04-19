package model

const (
	userBioMinLength = 0
	userBioMaxLength = 500
)

type UserBio struct {
	value string
}

func NewUserBio(value string) (UserBio, error) {
	if err := validateStringLength(value, userBioMinLength, userBioMaxLength, "自己紹介"); err != nil {
		return UserBio{}, err
	}

	return UserBio{value: value}, nil
}

func (b UserBio) Value() string {
	return b.value
}
