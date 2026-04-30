package admin

import (
	"testing"

	adminrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/repository"
)

var _ adminrepository.UserProfileQueryRepository = (*PostgresUserProfileQueryRepository)(nil)

func TestUserProfileRowToDomain(t *testing.T) {
	t.Parallel()

	row := userProfileRow{
		UserID:              "550e8400-e29b-41d4-a716-446655440000",
		OrganizationID:      "550e8400-e29b-41d4-a716-446655440001",
		UserName:            "Meshica Taro",
		Email:               "taro@example.com",
		IsActive:            true,
		IsSystemAdmin:       false,
		IsOrganizationAdmin: true,
		OrganizationName:    "新卒研修",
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
	if !profile.User.IsActive().Value() {
		t.Fatal("expected user to be active")
	}
	if profile.User.IsSystemAdmin().Value() {
		t.Fatal("expected user not to be system admin")
	}
	if !profile.User.IsOrganizationAdmin().Value() {
		t.Fatal("expected user to be organization admin")
	}
	if got := profile.Organization.ID().Value(); got != row.OrganizationID {
		t.Fatalf("expected organization id %q, got %q", row.OrganizationID, got)
	}
	if got := profile.Organization.Name().Value(); got != row.OrganizationName {
		t.Fatalf("expected organization name %q, got %q", row.OrganizationName, got)
	}
}
