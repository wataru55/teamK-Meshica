package storage

import (
	"context"
	"os"
	"strings"

	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/s3"
)

func NewS3AvatarObjectStorageFromEnv(ctx context.Context) (*S3AvatarObjectStorage, error) {
	bucket := strings.TrimSpace(os.Getenv(avatarUploadBucketEnvKey))
	if bucket == "" {
		return nil, nil
	}

	presignClient, err := newS3PresignClient(ctx)
	if err != nil {
		return nil, err
	}

	return NewS3AvatarObjectStorage(bucket, presignClient), nil
}

func newS3PresignClient(ctx context.Context) (*s3.PresignClient, error) {
	cfg, err := config.LoadDefaultConfig(ctx)
	if err != nil {
		return nil, err
	}

	return s3.NewPresignClient(s3.NewFromConfig(cfg)), nil
}
