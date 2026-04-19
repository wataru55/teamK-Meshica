package model

const (
	avatarPathMinLength = 1
	avatarPathMaxLength = 2048
)

type AvatarPath struct {
	value string
}

func NewAvatarPath(value string) (AvatarPath, error) {
	if err := validateStringLength(value, avatarPathMinLength, avatarPathMaxLength, "アバターパス"); err != nil {
		return AvatarPath{}, err
	}

	return AvatarPath{value: value}, nil
}

func (p AvatarPath) Value() string {
	return p.value
}
