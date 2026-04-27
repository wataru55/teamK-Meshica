package usecase

import (
	"context"
	"errors"
	"testing"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

func TestListTagsUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("returns all active tags when category is nil", func(t *testing.T) {
		t.Parallel()

		expected := []*communitymodel.Tag{
			newUsecaseTestTag(t, "tag-1", "food", "ラーメン"),
			newUsecaseTestTag(t, "tag-2", "topic", "ゲーム"),
		}

		useCase := NewListTagsUseCase(stubTagRepository{
			findActive: func(_ context.Context, category *communitymodel.TagCategory) ([]*communitymodel.Tag, error) {
				if category != nil {
					t.Fatalf("expected nil category, got %v", category)
				}
				return expected, nil
			},
		})

		output, err := useCase.Execute(context.Background(), ListTagsInput{Category: nil})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if len(output.Tags) != len(expected) {
			t.Fatalf("expected %d tags, got %d", len(expected), len(output.Tags))
		}
	})

	t.Run("forwards category filter to repository", func(t *testing.T) {
		t.Parallel()

		category := communitymodel.TagCategoryFood()
		useCase := NewListTagsUseCase(stubTagRepository{
			findActive: func(_ context.Context, got *communitymodel.TagCategory) ([]*communitymodel.Tag, error) {
				if got == nil {
					t.Fatal("expected non-nil category")
				}
				if !got.Equal(category) {
					t.Fatalf("expected category %v, got %v", category, got)
				}
				return []*communitymodel.Tag{newUsecaseTestTag(t, "tag-1", "food", "ラーメン")}, nil
			},
		})

		output, err := useCase.Execute(context.Background(), ListTagsInput{Category: &category})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if len(output.Tags) != 1 {
			t.Fatalf("expected 1 tag, got %d", len(output.Tags))
		}
	})

	t.Run("returns empty slice when repository returns nil", func(t *testing.T) {
		t.Parallel()

		useCase := NewListTagsUseCase(stubTagRepository{
			findActive: func(_ context.Context, _ *communitymodel.TagCategory) ([]*communitymodel.Tag, error) {
				return nil, nil
			},
		})

		output, err := useCase.Execute(context.Background(), ListTagsInput{Category: nil})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if output.Tags == nil {
			t.Fatal("expected non-nil tags slice")
		}
		if len(output.Tags) != 0 {
			t.Fatalf("expected empty tags, got %d", len(output.Tags))
		}
	})

	t.Run("propagates repository error", func(t *testing.T) {
		t.Parallel()

		repoErr := errors.New("db down")
		useCase := NewListTagsUseCase(stubTagRepository{
			findActive: func(_ context.Context, _ *communitymodel.TagCategory) ([]*communitymodel.Tag, error) {
				return nil, repoErr
			},
		})

		_, err := useCase.Execute(context.Background(), ListTagsInput{Category: nil})
		if !errors.Is(err, repoErr) {
			t.Fatalf("expected repo error, got %v", err)
		}
	})
}

type stubTagRepository struct {
	findActive func(ctx context.Context, category *communitymodel.TagCategory) ([]*communitymodel.Tag, error)
	findByIDs  func(ctx context.Context, ids []communitymodel.TagID) ([]*communitymodel.Tag, error)
}

func (s stubTagRepository) FindActive(ctx context.Context, category *communitymodel.TagCategory) ([]*communitymodel.Tag, error) {
	if s.findActive == nil {
		return nil, nil
	}
	return s.findActive(ctx, category)
}

func (s stubTagRepository) FindByIDs(ctx context.Context, ids []communitymodel.TagID) ([]*communitymodel.Tag, error) {
	if s.findByIDs == nil {
		return nil, nil
	}
	return s.findByIDs(ctx, ids)
}

func newUsecaseTestTag(t *testing.T, id, category, name string) *communitymodel.Tag {
	t.Helper()

	tagID, err := communitymodel.NewTagID(id)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	tagCategory, err := communitymodel.NewTagCategory(category)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	tagName, err := communitymodel.NewTagName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return communitymodel.NewTag(tagID, tagCategory, tagName, communitymodel.NewActiveStatus(true))
}
