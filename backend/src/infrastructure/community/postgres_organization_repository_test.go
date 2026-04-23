package community

import "testing"

func TestOrganizationRowToDomain(t *testing.T) {
	t.Parallel()

	row := organizationRow{
		ID:   "550e8400-e29b-41d4-a716-446655440001",
		Name: "新卒研修",
	}

	organization, err := row.toDomain()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if got := organization.ID().Value(); got != row.ID {
		t.Fatalf("expected organization id %q, got %q", row.ID, got)
	}
	if got := organization.Name().Value(); got != row.Name {
		t.Fatalf("expected organization name %q, got %q", row.Name, got)
	}
}
