package usecase

import (
	"context"
	"errors"
	"time"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

var (
	ErrAvatarUploadStorageNotConfigured  = errors.New("avatar upload storage is not configured")
	ErrAvatarUploadContentTypeRequired   = errors.New("avatar upload content type is required")
	ErrAvatarUploadContentTypeNotAllowed = errors.New("avatar upload content type is not allowed")
	ErrAvatarUploadSizeRequired          = errors.New("avatar upload size is required")
	ErrAvatarUploadSizeTooLarge          = errors.New("avatar upload size is too large")
)

type CreateMyAvatarUploadInput struct {
	UserID      communitymodel.UserID
	Filename    string
	ContentType string
	SizeBytes   uint64
}

type CreateMyAvatarUploadOutput struct {
	PresignedPostURL   string
	FormFields         map[string]string
	ObjectKey          string
	ExpiresAt          time.Time
	MaxSizeBytes       uint64
	AllowedContentType string
}

type CreateMyAvatarUploadUseCase interface {
	Execute(ctx context.Context, input CreateMyAvatarUploadInput) (*CreateMyAvatarUploadOutput, error)
}

type AvatarObjectStorage interface {
	CreateAvatarUpload(ctx context.Context, input CreateAvatarUploadStorageInput) (*PresignedPost, error)
}

type CreateAvatarUploadStorageInput struct {
	UserID      communitymodel.UserID
	Filename    string
	ContentType string
	SizeBytes   uint64
}

type PresignedPost struct {
	URL          string
	Fields       map[string]string
	ObjectKey    string
	ContentType  string
	ExpiresAt    time.Time
	MaxSizeBytes uint64
}

type createMyAvatarUploadUseCase struct {
	storage AvatarObjectStorage
}

func NewCreateMyAvatarUploadUseCase(storage AvatarObjectStorage) CreateMyAvatarUploadUseCase {
	return &createMyAvatarUploadUseCase{
		storage: storage,
	}
}

func (u *createMyAvatarUploadUseCase) Execute(ctx context.Context, input CreateMyAvatarUploadInput) (*CreateMyAvatarUploadOutput, error) {
	if u.storage == nil {
		return nil, ErrAvatarUploadStorageNotConfigured
	}

	post, err := u.storage.CreateAvatarUpload(ctx, CreateAvatarUploadStorageInput{
		UserID:      input.UserID,
		Filename:    input.Filename,
		ContentType: input.ContentType,
		SizeBytes:   input.SizeBytes,
	})
	if err != nil {
		return nil, err
	}

	return &CreateMyAvatarUploadOutput{
		PresignedPostURL:   post.URL,
		FormFields:         post.Fields,
		ObjectKey:          post.ObjectKey,
		ExpiresAt:          post.ExpiresAt,
		MaxSizeBytes:       post.MaxSizeBytes,
		AllowedContentType: post.ContentType,
	}, nil
}
