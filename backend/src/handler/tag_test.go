package handler

import (
	"context"
	"errors"
	"net/http"
	"testing"

	"connectrpc.com/connect"
	communityv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

func TestTagHandlerListTags(t *testing.T) {
	t.Parallel()

	t.Run("returns active tags with category mapping", func(t *testing.T) {
		t.Parallel()

		tags := []*communitymodel.Tag{
			newHandlerTestTag(t, "tag-food", "food", "ラーメン"),
			newHandlerTestTag(t, "tag-topic", "topic", "ゲーム"),
		}
		handler := newTestTagHandler(stubListTagsUseCase{
			execute: func(_ context.Context, input usecase.ListTagsInput) (*usecase.ListTagsOutput, error) {
				if input.Category != nil {
					t.Fatalf("expected nil category, got %v", input.Category)
				}
				return &usecase.ListTagsOutput{Tags: tags}, nil
			},
		}, stubLoginUserIDResolver{resolve: authedResolver("user-1")})

		req := connect.NewRequest(&communityv1.ListTagsRequest{})

		res, err := handler.ListTags(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		got := res.Msg.GetTags()
		if len(got) != 2 {
			t.Fatalf("expected 2 tags, got %d", len(got))
		}
		if got[0].GetId() != "tag-food" || got[0].GetCategory() != communityv1.TagCategory_TAG_CATEGORY_FOOD || got[0].GetName() != "ラーメン" {
			t.Fatalf("unexpected first tag: %+v", got[0])
		}
		if got[1].GetCategory() != communityv1.TagCategory_TAG_CATEGORY_TOPIC {
			t.Fatalf("expected topic category, got %v", got[1].GetCategory())
		}
	})

	t.Run("forwards food category filter to usecase", func(t *testing.T) {
		t.Parallel()

		handler := newTestTagHandler(stubListTagsUseCase{
			execute: func(_ context.Context, input usecase.ListTagsInput) (*usecase.ListTagsOutput, error) {
				if input.Category == nil {
					t.Fatal("expected non-nil category")
				}
				if !input.Category.Equal(communitymodel.TagCategoryFood()) {
					t.Fatalf("expected food category, got %v", input.Category)
				}
				return &usecase.ListTagsOutput{Tags: []*communitymodel.Tag{}}, nil
			},
		}, stubLoginUserIDResolver{resolve: authedResolver("user-1")})

		category := communityv1.TagCategory_TAG_CATEGORY_FOOD
		req := connect.NewRequest(&communityv1.ListTagsRequest{Category: &category})

		_, err := handler.ListTags(context.Background(), req)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("returns unauthenticated when login user id missing", func(t *testing.T) {
		t.Parallel()

		handler := newTestTagHandler(stubListTagsUseCase{
			execute: func(_ context.Context, _ usecase.ListTagsInput) (*usecase.ListTagsOutput, error) {
				t.Fatal("usecase should not be called when unauthenticated")
				return nil, nil
			},
		}, stubLoginUserIDResolver{resolve: func(_ http.Header) (string, error) { return "", nil }})

		req := connect.NewRequest(&communityv1.ListTagsRequest{})

		_, err := handler.ListTags(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})

	t.Run("returns unauthenticated when resolver fails", func(t *testing.T) {
		t.Parallel()

		handler := newTestTagHandler(stubListTagsUseCase{}, stubLoginUserIDResolver{
			resolve: func(_ http.Header) (string, error) { return "", errors.New("invalid token") },
		})

		req := connect.NewRequest(&communityv1.ListTagsRequest{})

		_, err := handler.ListTags(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeUnauthenticated)
	})

	t.Run("returns internal on unexpected usecase error", func(t *testing.T) {
		t.Parallel()

		handler := newTestTagHandler(stubListTagsUseCase{
			execute: func(_ context.Context, _ usecase.ListTagsInput) (*usecase.ListTagsOutput, error) {
				return nil, errors.New("boom")
			},
		}, stubLoginUserIDResolver{resolve: authedResolver("user-1")})

		req := connect.NewRequest(&communityv1.ListTagsRequest{})

		_, err := handler.ListTags(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeInternal)
	})

	t.Run("returns invalid argument on invalid category enum", func(t *testing.T) {
		t.Parallel()

		handler := newTestTagHandler(stubListTagsUseCase{}, stubLoginUserIDResolver{resolve: authedResolver("user-1")})

		invalidCategory := communityv1.TagCategory(999)
		req := connect.NewRequest(&communityv1.ListTagsRequest{Category: &invalidCategory})

		_, err := handler.ListTags(context.Background(), req)
		assertConnectErrorCode(t, err, connect.CodeInvalidArgument)
	})
}

func newTestTagHandler(
	listTagsUseCase usecase.ListTagsUseCase,
	loginUserIDResolver LoginUserIDResolver,
) *TagHandler {
	return NewTagHandler(listTagsUseCase, loginUserIDResolver)
}

type stubListTagsUseCase struct {
	execute func(ctx context.Context, input usecase.ListTagsInput) (*usecase.ListTagsOutput, error)
}

func (s stubListTagsUseCase) Execute(ctx context.Context, input usecase.ListTagsInput) (*usecase.ListTagsOutput, error) {
	if s.execute == nil {
		return &usecase.ListTagsOutput{Tags: []*communitymodel.Tag{}}, nil
	}
	return s.execute(ctx, input)
}

func newHandlerTestTag(t *testing.T, id, category, name string) *communitymodel.Tag {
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

func authedResolver(userID string) func(http.Header) (string, error) {
	return func(_ http.Header) (string, error) {
		return userID, nil
	}
}
