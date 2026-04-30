package usecase

import (
	"context"
	"errors"
	"strings"
	"time"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
)

var (
	ErrAvatarUploadStorageNotConfigured    = errors.New("avatar upload storage is not configured")
	ErrAvatarUploadRepositoryNotConfigured = errors.New("avatar upload repository is not configured")
	ErrAvatarUploadContentTypeRequired     = errors.New("avatar upload content type is required")
	ErrAvatarUploadContentTypeNotAllowed   = errors.New("avatar upload content type is not allowed")
	ErrAvatarUploadSizeRequired            = errors.New("avatar upload size is required")
	ErrAvatarUploadSizeTooLarge            = errors.New("avatar upload size is too large")
	ErrAvatarUploadObjectKeyRequired       = errors.New("avatar upload object key is required")
	ErrAvatarUploadObjectKeyForbidden      = errors.New("avatar upload object key is forbidden")
	ErrAvatarUploadObjectNotFound          = errors.New("avatar upload object is not found")
	ErrAvatarUploadObjectInvalid           = errors.New("avatar upload object is invalid")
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
	HeadAvatarObject(ctx context.Context, objectKey string) (*AvatarObjectMetadata, error)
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

type AvatarObjectMetadata struct {
	ObjectKey   string
	ContentType string
	SizeBytes   uint64
}

type FinalizeMyAvatarUploadInput struct {
	UserID    communitymodel.UserID
	ObjectKey string
}

type FinalizeMyAvatarUploadUseCase interface {
	Execute(ctx context.Context, input FinalizeMyAvatarUploadInput) (*communitymodel.UserProfile, error)
}

type createMyAvatarUploadUseCase struct {
	storage AvatarObjectStorage
}

type finalizeMyAvatarUploadUseCase struct {
	storage                AvatarObjectStorage
	userRepository         communityrepository.UserRepository
	organizationRepository communityrepository.OrganizationRepository
}

func NewCreateMyAvatarUploadUseCase(storage AvatarObjectStorage) CreateMyAvatarUploadUseCase {
	return &createMyAvatarUploadUseCase{
		storage: storage,
	}
}

func NewFinalizeMyAvatarUploadUseCase(
	storage AvatarObjectStorage,
	userRepository communityrepository.UserRepository,
	organizationRepository communityrepository.OrganizationRepository,
) FinalizeMyAvatarUploadUseCase {
	return &finalizeMyAvatarUploadUseCase{
		storage:                storage,
		userRepository:         userRepository,
		organizationRepository: organizationRepository,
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

func (u *finalizeMyAvatarUploadUseCase) Execute(ctx context.Context, input FinalizeMyAvatarUploadInput) (*communitymodel.UserProfile, error) {
	objectKey := strings.TrimSpace(input.ObjectKey)
	if objectKey == "" {
		return nil, ErrAvatarUploadObjectKeyRequired
	}
	if !strings.HasPrefix(objectKey, avatarObjectKeyOwnerPrefix(input.UserID)) {
		return nil, ErrAvatarUploadObjectKeyForbidden
	}

	if _, err := u.storage.HeadAvatarObject(ctx, objectKey); err != nil {
		return nil, err
	}

	user, err := u.userRepository.FindByID(ctx, input.UserID)
	if err != nil {
		return nil, err
	}
	if user == nil {
		return nil, communitymodel.ErrUserNotFound
	}

	avatarPath, err := communitymodel.NewAvatarPath(objectKey)
	if err != nil {
		return nil, err
	}
	if err := user.UpdateProfile(nil, nil, &avatarPath); err != nil {
		return nil, err
	}
	if err := u.userRepository.Save(ctx, user); err != nil {
		return nil, err
	}

	var organization *communitymodel.Organization
	if u.organizationRepository != nil {
		organization, err = u.organizationRepository.FindByID(ctx, user.OrganizationID())
		if err != nil {
			return nil, err
		}
	}

	return &communitymodel.UserProfile{
		User:         user,
		Organization: organization,
	}, nil
}

func avatarObjectKeyOwnerPrefix(userID communitymodel.UserID) string {
	return "users/" + userID.Value() + "/avatars/"
}
