package community

import (
	"database/sql"
	"testing"
)

func TestUserProfileRowToDomain(t *testing.T) {
	t.Parallel()

	row := userProfileRow{
		UserID:           "550e8400-e29b-41d4-a716-446655440000",
		OrganizationID:   "550e8400-e29b-41d4-a716-446655440001",
		UserName:         "Meshica Taro",
		Email:            "taro@example.com",
		AvatarPath:       sql.NullString{String: "/avatars/user-1.png", Valid: true},
		IsActive:         true,
		Bio:              sql.NullString{String: "よろしくお願いします", Valid: true},
		OrganizationName: "新卒研修",
	}

	profile, err := row.toDomain()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if got := profile.User.ID().Value(); got != row.UserID {
		t.Fatalf("expected user id %q, got %q", row.UserID, got)
	}
	if got := profile.User.OrganizationID().Value(); got != row.OrganizationID {
		t.Fatalf("expected organization id %q, got %q", row.OrganizationID, got)
	}
	if got := profile.User.Name().Value(); got != row.UserName {
		t.Fatalf("expected user name %q, got %q", row.UserName, got)
	}
	if got := profile.User.Email().Value(); got != row.Email {
		t.Fatalf("expected email %q, got %q", row.Email, got)
	}
	if profile.User.AvatarPath() == nil || profile.User.AvatarPath().Value() != row.AvatarPath.String {
		t.Fatalf("expected avatar path %q", row.AvatarPath.String)
	}
	if !profile.User.IsActive().Value() {
		t.Fatal("expected user to be active")
	}
	if profile.User.Bio() == nil || profile.User.Bio().Value() != row.Bio.String {
		t.Fatalf("expected bio %q", row.Bio.String)
	}
	if got := profile.Organization.Name().Value(); got != row.OrganizationName {
		t.Fatalf("expected organization name %q, got %q", row.OrganizationName, got)
	}
}

func TestUserProfileRowToDomainWithoutOptionalFields(t *testing.T) {
	t.Parallel()

	row := userProfileRow{
		UserID:           "550e8400-e29b-41d4-a716-446655440000",
		OrganizationID:   "550e8400-e29b-41d4-a716-446655440001",
		UserName:         "Meshica Taro",
		Email:            "taro@example.com",
		IsActive:         false,
		OrganizationName: "新卒研修",
	}

	profile, err := row.toDomain()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if profile.User.AvatarPath() != nil {
		t.Fatal("expected avatar path to be nil")
	}
	if profile.User.Bio() != nil {
		t.Fatal("expected bio to be nil")
	}
	if profile.User.IsActive().Value() {
		t.Fatal("expected user to be inactive")
	}
}
