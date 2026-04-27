package storage

import (
	"context"
	"errors"
	"path/filepath"
	"strings"
	"time"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/aws/transport/http"
	"github.com/aws/aws-sdk-go-v2/service/s3"
	"github.com/google/uuid"
)

const (
	avatarUploadBucketEnvKey = "AVATAR_UPLOAD_BUCKET"
	avatarUploadMaxSizeBytes = 5 * 1024 * 1024
	avatarUploadExpiresIn    = 5 * time.Minute
)

type S3AvatarObjectStorage struct {
	bucket        string
	client        *s3.Client
	presignClient *s3.PresignClient
	now           func() time.Time
}

func NewS3AvatarObjectStorage(bucket string, client *s3.Client, presignClient *s3.PresignClient) *S3AvatarObjectStorage {
	return &S3AvatarObjectStorage{
		bucket:        strings.TrimSpace(bucket),
		client:        client,
		presignClient: presignClient,
		now:           time.Now,
	}
}

var _ usecase.AvatarObjectStorage = (*S3AvatarObjectStorage)(nil)

func (s *S3AvatarObjectStorage) CreateAvatarUpload(ctx context.Context, input usecase.CreateAvatarUploadStorageInput) (*usecase.PresignedPost, error) {
	if s == nil || s.presignClient == nil || s.bucket == "" {
		return nil, usecase.ErrAvatarUploadStorageNotConfigured
	}

	contentType, err := normalizeAvatarUploadContentType(input.ContentType)
	if err != nil {
		return nil, err
	}
	if err := validateAvatarUploadSize(input.SizeBytes); err != nil {
		return nil, err
	}
	objectKey := newAvatarObjectKey(input.UserID.Value(), input.Filename, contentType)

	post, err := s.presignClient.PresignPostObject(ctx, &s3.PutObjectInput{
		Bucket:      aws.String(s.bucket),
		Key:         aws.String(objectKey),
		ContentType: aws.String(contentType),
	}, func(options *s3.PresignPostOptions) {
		options.Expires = avatarUploadExpiresIn
		options.Conditions = []any{
			[]any{"content-length-range", 1, avatarUploadMaxSizeBytes},
			map[string]string{"Content-Type": contentType},
		}
	})
	if err != nil {
		return nil, err
	}

	fields := make(map[string]string, len(post.Values)+1)
	for key, value := range post.Values {
		fields[key] = value
	}
	fields["Content-Type"] = contentType

	return &usecase.PresignedPost{
		URL:          post.URL,
		Fields:       fields,
		ObjectKey:    objectKey,
		ContentType:  contentType,
		ExpiresAt:    s.now().Add(avatarUploadExpiresIn),
		MaxSizeBytes: avatarUploadMaxSizeBytes,
	}, nil
}

func (s *S3AvatarObjectStorage) HeadAvatarObject(ctx context.Context, objectKey string) (*usecase.AvatarObjectMetadata, error) {
	if s == nil || s.client == nil || s.bucket == "" {
		return nil, usecase.ErrAvatarUploadStorageNotConfigured
	}

	key := strings.TrimSpace(objectKey)
	if key == "" {
		return nil, usecase.ErrAvatarUploadObjectKeyRequired
	}

	object, err := s.client.HeadObject(ctx, &s3.HeadObjectInput{
		Bucket: aws.String(s.bucket),
		Key:    aws.String(key),
	})
	if err != nil {
		if isS3ObjectNotFoundError(err) {
			return nil, usecase.ErrAvatarUploadObjectNotFound
		}
		return nil, err
	}

	contentType, err := normalizeAvatarUploadContentType(aws.ToString(object.ContentType))
	if err != nil {
		return nil, usecase.ErrAvatarUploadObjectInvalid
	}
	if object.ContentLength == nil || *object.ContentLength < 1 {
		return nil, usecase.ErrAvatarUploadObjectInvalid
	}
	sizeBytes := uint64(*object.ContentLength)
	if err := validateAvatarUploadSize(sizeBytes); err != nil {
		return nil, usecase.ErrAvatarUploadObjectInvalid
	}

	return &usecase.AvatarObjectMetadata{
		ObjectKey:   key,
		ContentType: contentType,
		SizeBytes:   sizeBytes,
	}, nil
}

func normalizeAvatarUploadContentType(contentType string) (string, error) {
	normalized := strings.ToLower(strings.TrimSpace(contentType))
	if normalized == "" {
		return "", usecase.ErrAvatarUploadContentTypeRequired
	}

	switch normalized {
	case "image/jpeg", "image/png", "image/webp":
		return normalized, nil
	default:
		return "", usecase.ErrAvatarUploadContentTypeNotAllowed
	}
}

func validateAvatarUploadSize(sizeBytes uint64) error {
	if sizeBytes == 0 {
		return usecase.ErrAvatarUploadSizeRequired
	}
	if sizeBytes > avatarUploadMaxSizeBytes {
		return usecase.ErrAvatarUploadSizeTooLarge
	}
	return nil
}

func isS3ObjectNotFoundError(err error) bool {
	var responseErr *http.ResponseError
	if errors.As(err, &responseErr) {
		switch responseErr.Response.StatusCode {
		case 403, 404:
			return true
		}
	}
	return false
}

func newAvatarObjectKey(userID string, filename string, contentType string) string {
	ext := avatarObjectExtension(filename, contentType)
	return "users/" + userID + "/avatars/" + uuid.NewString() + ext
}

func avatarObjectExtension(filename string, contentType string) string {
	ext := strings.ToLower(filepath.Ext(strings.TrimSpace(filename)))
	switch ext {
	case ".jpg", ".jpeg":
		if contentType == "image/jpeg" {
			return ".jpg"
		}
	case ".png":
		if contentType == "image/png" {
			return ".png"
		}
	case ".webp":
		if contentType == "image/webp" {
			return ".webp"
		}
	}

	switch contentType {
	case "image/jpeg":
		return ".jpg"
	case "image/png":
		return ".png"
	case "image/webp":
		return ".webp"
	default:
		return ""
	}
}
