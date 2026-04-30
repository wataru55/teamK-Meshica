package usecase

import (
	"context"
	"errors"
	"testing"
	"time"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

func TestCreateMyAvatarUploadUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("creates presigned post", func(t *testing.T) {
		t.Parallel()

		expiresAt := time.Date(2026, 4, 27, 10, 5, 0, 0, time.UTC)
		useCase := NewCreateMyAvatarUploadUseCase(stubAvatarObjectStorage{
			createAvatarUpload: func(_ context.Context, input CreateAvatarUploadStorageInput) (*PresignedPost, error) {
				if input.UserID != newAvatarUploadUserID(t) {
					t.Fatalf("expected user id %q, got %q", newAvatarUploadUserID(t), input.UserID)
				}
				if input.Filename != "avatar.png" {
					t.Fatalf("expected filename %q, got %q", "avatar.png", input.Filename)
				}
				if input.ContentType != " IMAGE/PNG " {
					t.Fatalf("expected content type %q, got %q", " IMAGE/PNG ", input.ContentType)
				}
				if input.SizeBytes != 1024 {
					t.Fatalf("expected size %d, got %d", 1024, input.SizeBytes)
				}
				return &PresignedPost{
					URL:          "https://bucket.s3.ap-northeast-1.amazonaws.com",
					Fields:       map[string]string{"key": "users/33333333-3333-3333-3333-333333333331/avatars/avatar.png"},
					ObjectKey:    "users/33333333-3333-3333-3333-333333333331/avatars/avatar.png",
					ContentType:  "image/png",
					ExpiresAt:    expiresAt,
					MaxSizeBytes: 5 * 1024 * 1024,
				}, nil
			},
		})

		output, err := useCase.Execute(context.Background(), CreateMyAvatarUploadInput{
			UserID:      newAvatarUploadUserID(t),
			Filename:    "avatar.png",
			ContentType: " IMAGE/PNG ",
			SizeBytes:   1024,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if output.PresignedPostURL == "" {
			t.Fatal("expected presigned post url")
		}
		if output.FormFields["key"] == "" {
			t.Fatal("expected key form field")
		}
		if output.AllowedContentType != "image/png" {
			t.Fatalf("expected allowed content type %q, got %q", "image/png", output.AllowedContentType)
		}
		if output.MaxSizeBytes != 5*1024*1024 {
			t.Fatalf("expected max size %d, got %d", 5*1024*1024, output.MaxSizeBytes)
		}
	})

	t.Run("returns invalid content type", func(t *testing.T) {
		t.Parallel()

		useCase := NewCreateMyAvatarUploadUseCase(stubAvatarObjectStorage{
			createAvatarUpload: func(_ context.Context, _ CreateAvatarUploadStorageInput) (*PresignedPost, error) {
				return nil, ErrAvatarUploadContentTypeNotAllowed
			},
		})
		_, err := useCase.Execute(context.Background(), CreateMyAvatarUploadInput{
			UserID:      newAvatarUploadUserID(t),
			ContentType: "text/plain",
			SizeBytes:   1024,
		})
		if !errors.Is(err, ErrAvatarUploadContentTypeNotAllowed) {
			t.Fatalf("expected error %v, got %v", ErrAvatarUploadContentTypeNotAllowed, err)
		}
	})

	t.Run("returns too large size", func(t *testing.T) {
		t.Parallel()

		useCase := NewCreateMyAvatarUploadUseCase(stubAvatarObjectStorage{
			createAvatarUpload: func(_ context.Context, _ CreateAvatarUploadStorageInput) (*PresignedPost, error) {
				return nil, ErrAvatarUploadSizeTooLarge
			},
		})
		_, err := useCase.Execute(context.Background(), CreateMyAvatarUploadInput{
			UserID:      newAvatarUploadUserID(t),
			ContentType: "image/jpeg",
			SizeBytes:   5*1024*1024 + 1,
		})
		if !errors.Is(err, ErrAvatarUploadSizeTooLarge) {
			t.Fatalf("expected error %v, got %v", ErrAvatarUploadSizeTooLarge, err)
		}
	})
}

func TestFinalizeMyAvatarUploadUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("updates avatar path after head object succeeds", func(t *testing.T) {
		t.Parallel()

		user := newAvatarUploadUser(t)
		organization := communitymodel.NewOrganization(
			communitymodel.NewOrganizationID("org-1"),
			mustAvatarUploadOrganizationName(t, "新卒研修"),
		)
		useCase := NewFinalizeMyAvatarUploadUseCase(
			stubAvatarObjectStorage{
				headAvatarObject: func(_ context.Context, objectKey string) (*AvatarObjectMetadata, error) {
					if objectKey != "users/33333333-3333-3333-3333-333333333331/avatars/avatar.png" {
						t.Fatalf("unexpected object key: %s", objectKey)
					}
					return &AvatarObjectMetadata{
						ObjectKey:   objectKey,
						ContentType: "image/png",
						SizeBytes:   1024,
					}, nil
				},
			},
			stubAvatarUploadUserRepository{
				findByID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
					if id != newAvatarUploadUserID(t) {
						t.Fatalf("expected user id %q, got %q", newAvatarUploadUserID(t), id)
					}
					return user, nil
				},
				save: func(_ context.Context, savedUser *communitymodel.User) error {
					if savedUser.AvatarPath() == nil {
						t.Fatal("expected avatar path")
					}
					if savedUser.AvatarPath().Value() != "users/33333333-3333-3333-3333-333333333331/avatars/avatar.png" {
						t.Fatalf("unexpected avatar path: %s", savedUser.AvatarPath().Value())
					}
					return nil
				},
			},
			stubAvatarUploadOrganizationRepository{
				findByID: func(_ context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error) {
					if id.Value() != "org-1" {
						t.Fatalf("expected organization id %q, got %q", "org-1", id.Value())
					}
					return organization, nil
				},
			},
		)

		output, err := useCase.Execute(context.Background(), FinalizeMyAvatarUploadInput{
			UserID:    newAvatarUploadUserID(t),
			ObjectKey: "users/33333333-3333-3333-3333-333333333331/avatars/avatar.png",
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if output.User.AvatarPath() == nil {
			t.Fatal("expected avatar path")
		}
		if output.Organization == nil || output.Organization.Name().Value() != "新卒研修" {
			t.Fatalf("unexpected organization: %+v", output.Organization)
		}
	})

	t.Run("returns object key required", func(t *testing.T) {
		t.Parallel()

		useCase := NewFinalizeMyAvatarUploadUseCase(stubAvatarObjectStorage{}, stubAvatarUploadUserRepository{}, nil)
		_, err := useCase.Execute(context.Background(), FinalizeMyAvatarUploadInput{
			UserID:    newAvatarUploadUserID(t),
			ObjectKey: " ",
		})
		if !errors.Is(err, ErrAvatarUploadObjectKeyRequired) {
			t.Fatalf("expected error %v, got %v", ErrAvatarUploadObjectKeyRequired, err)
		}
	})

	t.Run("returns forbidden for other user's object key", func(t *testing.T) {
		t.Parallel()

		useCase := NewFinalizeMyAvatarUploadUseCase(stubAvatarObjectStorage{}, stubAvatarUploadUserRepository{}, nil)
		_, err := useCase.Execute(context.Background(), FinalizeMyAvatarUploadInput{
			UserID:    newAvatarUploadUserID(t),
			ObjectKey: "users/99999999-9999-9999-9999-999999999999/avatars/avatar.png",
		})
		if !errors.Is(err, ErrAvatarUploadObjectKeyForbidden) {
			t.Fatalf("expected error %v, got %v", ErrAvatarUploadObjectKeyForbidden, err)
		}
	})

	t.Run("returns object not found from storage", func(t *testing.T) {
		t.Parallel()

		useCase := NewFinalizeMyAvatarUploadUseCase(
			stubAvatarObjectStorage{
				headAvatarObject: func(context.Context, string) (*AvatarObjectMetadata, error) {
					return nil, ErrAvatarUploadObjectNotFound
				},
			},
			stubAvatarUploadUserRepository{},
			nil,
		)
		_, err := useCase.Execute(context.Background(), FinalizeMyAvatarUploadInput{
			UserID:    newAvatarUploadUserID(t),
			ObjectKey: "users/33333333-3333-3333-3333-333333333331/avatars/avatar.png",
		})
		if !errors.Is(err, ErrAvatarUploadObjectNotFound) {
			t.Fatalf("expected error %v, got %v", ErrAvatarUploadObjectNotFound, err)
		}
	})
}

type stubAvatarObjectStorage struct {
	createAvatarUpload func(context.Context, CreateAvatarUploadStorageInput) (*PresignedPost, error)
	headAvatarObject   func(context.Context, string) (*AvatarObjectMetadata, error)
}

func (s stubAvatarObjectStorage) CreateAvatarUpload(ctx context.Context, input CreateAvatarUploadStorageInput) (*PresignedPost, error) {
	if s.createAvatarUpload == nil {
		return &PresignedPost{}, nil
	}
	return s.createAvatarUpload(ctx, input)
}

func (s stubAvatarObjectStorage) HeadAvatarObject(ctx context.Context, objectKey string) (*AvatarObjectMetadata, error) {
	if s.headAvatarObject == nil {
		return &AvatarObjectMetadata{}, nil
	}
	return s.headAvatarObject(ctx, objectKey)
}

type stubAvatarUploadUserRepository struct {
	findByID func(context.Context, communitymodel.UserID) (*communitymodel.User, error)
	save     func(context.Context, *communitymodel.User) error
}

func (r stubAvatarUploadUserRepository) FindByID(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
	if r.findByID == nil {
		return nil, nil
	}
	return r.findByID(ctx, id)
}

func (r stubAvatarUploadUserRepository) Save(ctx context.Context, user *communitymodel.User) error {
	if r.save == nil {
		return nil
	}
	return r.save(ctx, user)
}

type stubAvatarUploadOrganizationRepository struct {
	findByID func(context.Context, communitymodel.OrganizationID) (*communitymodel.Organization, error)
}

func (r stubAvatarUploadOrganizationRepository) FindByID(ctx context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error) {
	if r.findByID == nil {
		return nil, nil
	}
	return r.findByID(ctx, id)
}

func newAvatarUploadUserID(t *testing.T) communitymodel.UserID {
	t.Helper()

	userID, err := communitymodel.NewUserID("33333333-3333-3333-3333-333333333331")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return userID
}

func newAvatarUploadUser(t *testing.T) *communitymodel.User {
	t.Helper()

	name, err := communitymodel.NewUserName("Meshica Taro")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	email, err := communitymodel.NewEmail("taro@example.com")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	bio, err := communitymodel.NewUserBio("よろしくお願いします")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return communitymodel.NewUser(
		newAvatarUploadUserID(t),
		communitymodel.NewOrganizationID("org-1"),
		name,
		email,
		nil,
		communitymodel.NewActiveStatus(true),
		&bio,
	)
}

func mustAvatarUploadOrganizationName(t *testing.T, value string) communitymodel.OrganizationName {
	t.Helper()

	name, err := communitymodel.NewOrganizationName(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return name
}
