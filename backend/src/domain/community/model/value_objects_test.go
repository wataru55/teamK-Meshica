package model

import (
	"strings"
	"testing"
)

func TestNewActiveStatus(t *testing.T) {
	t.Parallel()

	status := NewActiveStatus(true)

	if !status.Value() {
		t.Fatal("expected active status to be true")
	}
}

func TestNewAvatarPath(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		value     string
		wantValue string
		wantErr   string
	}{
		{
			name:      "valid",
			value:     "/avatars/user-1.png",
			wantValue: "/avatars/user-1.png",
		},
		{
			name:    "empty",
			value:   "",
			wantErr: "アバターパスは1文字以上で入力してください",
		},
		{
			name:    "too long",
			value:   strings.Repeat("a", avatarPathMaxLength+1),
			wantErr: "アバターパスは2048文字以内で入力してください",
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := NewAvatarPath(tt.value)
			if tt.wantErr != "" {
				if err == nil || err.Error() != tt.wantErr {
					t.Fatalf("expected error %q, got %v", tt.wantErr, err)
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got.Value() != tt.wantValue {
				t.Fatalf("expected %q, got %q", tt.wantValue, got.Value())
			}
		})
	}
}

func TestNewEmail(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		value     string
		wantValue string
		wantErr   string
	}{
		{
			name:      "normalizes case and spaces",
			value:     "  TEST@Example.COM  ",
			wantValue: "test@example.com",
		},
		{
			name:    "invalid format",
			value:   "not-an-email",
			wantErr: "メールアドレスの形式が不正です",
		},
		{
			name:    "display name not allowed",
			value:   "Taro <test@example.com>",
			wantErr: "メールアドレスに表示名は含められません",
		},
		{
			name:    "too short",
			value:   "a@",
			wantErr: "メールアドレスは3文字以上で入力してください",
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := NewEmail(tt.value)
			if tt.wantErr != "" {
				if err == nil || err.Error() != tt.wantErr {
					t.Fatalf("expected error %q, got %v", tt.wantErr, err)
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got.Value() != tt.wantValue {
				t.Fatalf("expected %q, got %q", tt.wantValue, got.Value())
			}
		})
	}
}

func TestNewOrganizationName(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		value     string
		wantValue string
		wantErr   string
	}{
		{
			name:      "valid",
			value:     "メディア事業部",
			wantValue: "メディア事業部",
		},
		{
			name:    "empty",
			value:   "",
			wantErr: "組織名は1文字以上で入力してください",
		},
		{
			name:    "too long",
			value:   strings.Repeat("あ", organizationNameMaxLength+1),
			wantErr: "組織名は100文字以内で入力してください",
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := NewOrganizationName(tt.value)
			if tt.wantErr != "" {
				if err == nil || err.Error() != tt.wantErr {
					t.Fatalf("expected error %q, got %v", tt.wantErr, err)
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got.Value() != tt.wantValue {
				t.Fatalf("expected %q, got %q", tt.wantValue, got.Value())
			}
		})
	}
}

func TestNewUserBio(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		value     string
		wantValue string
		wantErr   string
	}{
		{
			name:      "valid empty",
			value:     "",
			wantValue: "",
		},
		{
			name:      "valid",
			value:     "部署横断でつながりたいです。",
			wantValue: "部署横断でつながりたいです。",
		},
		{
			name:    "too long",
			value:   strings.Repeat("あ", userBioMaxLength+1),
			wantErr: "自己紹介は500文字以内で入力してください",
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := NewUserBio(tt.value)
			if tt.wantErr != "" {
				if err == nil || err.Error() != tt.wantErr {
					t.Fatalf("expected error %q, got %v", tt.wantErr, err)
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got.Value() != tt.wantValue {
				t.Fatalf("expected %q, got %q", tt.wantValue, got.Value())
			}
		})
	}
}

func TestNewUserIDAndOrganizationID(t *testing.T) {
	t.Parallel()

	userID, err := NewUserID("user-1")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if userID.Value() != "user-1" {
		t.Fatalf("expected user id %q, got %q", "user-1", userID.Value())
	}

	if _, err := NewUserID("   "); err == nil || err.Error() != "user id is required" {
		t.Fatalf("unexpected error: %v", err)
	}

	orgID := NewOrganizationID("org-1")
	if orgID.Value() != "org-1" {
		t.Fatalf("expected organization id %q, got %q", "org-1", orgID.Value())
	}
}

func TestNewUserName(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		value     string
		wantValue string
		wantErr   string
	}{
		{
			name:      "valid",
			value:     "Meshica Taro",
			wantValue: "Meshica Taro",
		},
		{
			name:    "empty",
			value:   "",
			wantErr: "ユーザー名は1文字以上で入力してください",
		},
		{
			name:    "too long",
			value:   strings.Repeat("a", userNameMaxLength+1),
			wantErr: "ユーザー名は50文字以内で入力してください",
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := NewUserName(tt.value)
			if tt.wantErr != "" {
				if err == nil || err.Error() != tt.wantErr {
					t.Fatalf("expected error %q, got %v", tt.wantErr, err)
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if got.Value() != tt.wantValue {
				t.Fatalf("expected %q, got %q", tt.wantValue, got.Value())
			}
		})
	}
}

func TestValidateStringLength(t *testing.T) {
	t.Parallel()

	if err := validateStringLength("ab", 1, 3, "項目"); err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if err := validateStringLength("", 1, 3, "項目"); err == nil || err.Error() != "項目は1文字以上で入力してください" {
		t.Fatalf("unexpected min length error: %v", err)
	}

	if err := validateStringLength("abcd", 1, 3, "項目"); err == nil || err.Error() != "項目は3文字以内で入力してください" {
		t.Fatalf("unexpected max length error: %v", err)
	}
}
