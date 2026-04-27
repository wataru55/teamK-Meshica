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

	client, presignClient, err := newS3Clients(ctx)
	if err != nil {
		return nil, err
	}

	return NewS3AvatarObjectStorage(bucket, client, presignClient), nil
}

func newS3Clients(ctx context.Context) (*s3.Client, *s3.PresignClient, error) {
	cfg, err := config.LoadDefaultConfig(ctx)
	if err != nil {
		return nil, nil, err
	}

	client := s3.NewFromConfig(cfg)
	return client, s3.NewPresignClient(client), nil
}
