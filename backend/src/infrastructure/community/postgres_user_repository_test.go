package community

import (
	"database/sql"
	"testing"
)

func TestUserRowToDomain(t *testing.T) {
	t.Parallel()

	row := userRow{
		ID:             "550e8400-e29b-41d4-a716-446655440000",
		OrganizationID: "550e8400-e29b-41d4-a716-446655440001",
		Name:           "Meshica Taro",
		Email:          "taro@example.com",
		AvatarPath:     sql.NullString{String: "/avatars/user-1.png", Valid: true},
		IsActive:       true,
		Bio:            sql.NullString{String: "よろしくお願いします", Valid: true},
	}

	user, err := row.toDomain()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if got := user.ID().Value(); got != row.ID {
		t.Fatalf("expected user id %q, got %q", row.ID, got)
	}
	if got := user.OrganizationID().Value(); got != row.OrganizationID {
		t.Fatalf("expected organization id %q, got %q", row.OrganizationID, got)
	}
	if got := user.Name().Value(); got != row.Name {
		t.Fatalf("expected user name %q, got %q", row.Name, got)
	}
	if got := user.Email().Value(); got != row.Email {
		t.Fatalf("expected email %q, got %q", row.Email, got)
	}
	if user.AvatarPath() == nil || user.AvatarPath().Value() != row.AvatarPath.String {
		t.Fatalf("expected avatar path %q", row.AvatarPath.String)
	}
	if user.Bio() == nil || user.Bio().Value() != row.Bio.String {
		t.Fatalf("expected bio %q", row.Bio.String)
	}
	if !user.IsActive().Value() {
		t.Fatal("expected active user")
	}
}

func TestUserRowToDomainWithoutOptionalFields(t *testing.T) {
	t.Parallel()

	row := userRow{
		ID:             "550e8400-e29b-41d4-a716-446655440000",
		OrganizationID: "550e8400-e29b-41d4-a716-446655440001",
		Name:           "Meshica Taro",
		Email:          "taro@example.com",
		IsActive:       false,
	}

	user, err := row.toDomain()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if user.AvatarPath() != nil {
		t.Fatal("expected nil avatar path")
	}
	if user.Bio() != nil {
		t.Fatal("expected nil bio")
	}
	if user.IsActive().Value() {
		t.Fatal("expected inactive user")
	}
}
