package admin

import (
	"testing"

	adminrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/repository"
)

var _ adminrepository.UserRepository = (*PostgresUserRepository)(nil)

func TestUserRowToDomain(t *testing.T) {
	t.Parallel()

	row := userRow{
		ID:                  "550e8400-e29b-41d4-a716-446655440000",
		OrganizationID:      "550e8400-e29b-41d4-a716-446655440001",
		Name:                "Meshica Taro",
		Email:               "taro@example.com",
		IsActive:            true,
		IsSystemAdmin:       true,
		IsOrganizationAdmin: false,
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
	if !user.IsActive().Value() {
		t.Fatal("expected user to be active")
	}
	if !user.IsSystemAdmin().Value() {
		t.Fatal("expected user to be system admin")
	}
	if user.IsOrganizationAdmin().Value() {
		t.Fatal("expected user not to be organization admin")
	}
}
