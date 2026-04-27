package storage

import (
	"errors"
	"testing"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

func TestNormalizeAvatarUploadContentType(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name        string
		contentType string
		want        string
		wantErr     error
	}{
		{
			name:        "jpeg",
			contentType: " IMAGE/JPEG ",
			want:        "image/jpeg",
		},
		{
			name:        "png",
			contentType: "image/png",
			want:        "image/png",
		},
		{
			name:        "webp",
			contentType: "image/webp",
			want:        "image/webp",
		},
		{
			name:        "empty",
			contentType: " ",
			wantErr:     usecase.ErrAvatarUploadContentTypeRequired,
		},
		{
			name:        "not allowed",
			contentType: "text/plain",
			wantErr:     usecase.ErrAvatarUploadContentTypeNotAllowed,
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := normalizeAvatarUploadContentType(tt.contentType)
			if !errors.Is(err, tt.wantErr) {
				t.Fatalf("expected error %v, got %v", tt.wantErr, err)
			}
			if got != tt.want {
				t.Fatalf("expected content type %q, got %q", tt.want, got)
			}
		})
	}
}

func TestAvatarObjectExtension(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name        string
		filename    string
		contentType string
		want        string
	}{
		{
			name:        "keeps matching jpg extension",
			filename:    "avatar.jpeg",
			contentType: "image/jpeg",
			want:        ".jpg",
		},
		{
			name:        "keeps matching png extension",
			filename:    "avatar.png",
			contentType: "image/png",
			want:        ".png",
		},
		{
			name:        "keeps matching webp extension",
			filename:    "avatar.webp",
			contentType: "image/webp",
			want:        ".webp",
		},
		{
			name:        "uses content type when filename extension mismatches",
			filename:    "avatar.png",
			contentType: "image/jpeg",
			want:        ".jpg",
		},
		{
			name:        "uses content type when filename has no extension",
			filename:    "avatar",
			contentType: "image/webp",
			want:        ".webp",
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got := avatarObjectExtension(tt.filename, tt.contentType)
			if got != tt.want {
				t.Fatalf("expected extension %q, got %q", tt.want, got)
			}
		})
	}
}

func TestValidateAvatarUploadSize(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		sizeBytes uint64
		wantErr   error
	}{
		{
			name:      "empty",
			sizeBytes: 0,
			wantErr:   usecase.ErrAvatarUploadSizeRequired,
		},
		{
			name:      "too large",
			sizeBytes: avatarUploadMaxSizeBytes + 1,
			wantErr:   usecase.ErrAvatarUploadSizeTooLarge,
		},
		{
			name:      "allowed",
			sizeBytes: avatarUploadMaxSizeBytes,
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			err := validateAvatarUploadSize(tt.sizeBytes)
			if !errors.Is(err, tt.wantErr) {
				t.Fatalf("expected error %v, got %v", tt.wantErr, err)
			}
		})
	}
}
