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

type stubAvatarObjectStorage struct {
	createAvatarUpload func(context.Context, CreateAvatarUploadStorageInput) (*PresignedPost, error)
}

func (s stubAvatarObjectStorage) CreateAvatarUpload(ctx context.Context, input CreateAvatarUploadStorageInput) (*PresignedPost, error) {
	if s.createAvatarUpload == nil {
		return &PresignedPost{}, nil
	}
	return s.createAvatarUpload(ctx, input)
}

func newAvatarUploadUserID(t *testing.T) communitymodel.UserID {
	t.Helper()

	userID, err := communitymodel.NewUserID("33333333-3333-3333-3333-333333333331")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return userID
}
