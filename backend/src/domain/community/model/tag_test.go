package model

import (
	"strings"
	"testing"
)

func TestNewTagID(t *testing.T) {
	t.Parallel()

	t.Run("valid", func(t *testing.T) {
		t.Parallel()

		got, err := NewTagID("  44444444-4444-4444-4444-444444440001  ")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got.Value() != "44444444-4444-4444-4444-444444440001" {
			t.Fatalf("expected trimmed value, got %q", got.Value())
		}
	})

	t.Run("empty", func(t *testing.T) {
		t.Parallel()

		if _, err := NewTagID("   "); err == nil || err.Error() != "tag id is required" {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("too long", func(t *testing.T) {
		t.Parallel()

		if _, err := NewTagID(strings.Repeat("a", 256)); err == nil {
			t.Fatal("expected error for too long tag id")
		}
	})
}

func TestNewTagName(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		value     string
		wantValue string
		wantErr   string
	}{
		{name: "valid", value: "ラーメン", wantValue: "ラーメン"},
		{name: "empty", value: "", wantErr: "タグ名は1文字以上で入力してください"},
		{name: "too long", value: strings.Repeat("あ", tagNameMaxLength+1), wantErr: "タグ名は30文字以内で入力してください"},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			got, err := NewTagName(tt.value)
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

func TestNewTagAndGetters(t *testing.T) {
	t.Parallel()

	tagID, err := NewTagID("44444444-4444-4444-4444-444444440001")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	tagName, err := NewTagName("ラーメン")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	tag := NewTag(tagID, tagName, NewActiveStatus(true))

	if !tag.ID().Equal(tagID) {
		t.Fatal("expected tag id to be preserved")
	}
	if got := tag.Name().Value(); got != "ラーメン" {
		t.Fatalf("expected name %q, got %q", "ラーメン", got)
	}
	if !tag.IsActive().Value() {
		t.Fatal("expected tag to be active")
	}
}
