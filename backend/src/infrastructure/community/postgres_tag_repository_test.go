package community

import "testing"

func TestTagRowToDomain(t *testing.T) {
	t.Parallel()

	row := tagRow{
		ID:       "44444444-4444-4444-4444-444444440001",
		Name:     "ラーメン",
		IsActive: true,
	}

	tag, err := row.toDomain()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if got := tag.ID().Value(); got != row.ID {
		t.Fatalf("expected tag id %q, got %q", row.ID, got)
	}
	if got := tag.Name().Value(); got != row.Name {
		t.Fatalf("expected tag name %q, got %q", row.Name, got)
	}
	if !tag.IsActive().Value() {
		t.Fatal("expected tag to be active")
	}
}

func TestTagRowToDomainWithInactive(t *testing.T) {
	t.Parallel()

	row := tagRow{
		ID:       "44444444-4444-4444-4444-444444440007",
		Name:     "技術",
		IsActive: false,
	}

	tag, err := row.toDomain()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if tag.IsActive().Value() {
		t.Fatal("expected tag to be inactive")
	}
}

func TestTagRowsToDomain(t *testing.T) {
	t.Parallel()

	rows := []tagRow{
		{
			ID:       "44444444-4444-4444-4444-444444440001",
			Name:     "ラーメン",
			IsActive: true,
		},
		{
			ID:       "44444444-4444-4444-4444-444444440007",
			Name:     "技術",
			IsActive: true,
		},
	}

	tags, err := tagRowsToDomain(rows)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if len(tags) != 2 {
		t.Fatalf("expected 2 tags, got %d", len(tags))
	}
	if got := tags[0].Name().Value(); got != "ラーメン" {
		t.Fatalf("expected first name %q, got %q", "ラーメン", got)
	}
	if got := tags[1].Name().Value(); got != "技術" {
		t.Fatalf("expected second name %q, got %q", "技術", got)
	}
}

func TestTagRowsToDomainEmpty(t *testing.T) {
	t.Parallel()

	tags, err := tagRowsToDomain(nil)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if len(tags) != 0 {
		t.Fatalf("expected empty slice, got %d entries", len(tags))
	}
}
