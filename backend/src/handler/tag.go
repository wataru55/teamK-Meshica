package handler

import (
	"context"
	"errors"

	"connectrpc.com/connect"
	communityv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1/communityv1connect"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

type TagHandler struct {
	communityv1connect.UnimplementedTagServiceHandler
	listTagsUseCase     usecase.ListTagsUseCase
	loginUserIDResolver LoginUserIDResolver
}

func NewTagHandler(
	listTagsUseCase usecase.ListTagsUseCase,
	loginUserIDResolver LoginUserIDResolver,
) *TagHandler {
	return &TagHandler{
		listTagsUseCase:     listTagsUseCase,
		loginUserIDResolver: loginUserIDResolver,
	}
}

func (h *TagHandler) ListTags(
	ctx context.Context,
	req *connect.Request[communityv1.ListTagsRequest],
) (*connect.Response[communityv1.ListTagsResponse], error) {
	loginUserID, err := h.loginUserIDResolver.Resolve(req.Header())
	if err != nil {
		return nil, connect.NewError(connect.CodeUnauthenticated, err)
	}
	if _, err := communitymodel.NewUserID(loginUserID); err != nil {
		return nil, connect.NewError(connect.CodeUnauthenticated, err)
	}

	category, err := newOptionalTagCategory(req.Msg.GetCategory())
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}

	output, err := h.listTagsUseCase.Execute(ctx, usecase.ListTagsInput{
		Category: category,
	})
	if err != nil {
		return nil, mapListTagsError(err)
	}

	protoTags := make([]*communityv1.Tag, 0, len(output.Tags))
	for _, tag := range output.Tags {
		protoTags = append(protoTags, newTagResponse(tag))
	}

	return connect.NewResponse(&communityv1.ListTagsResponse{
		Tags: protoTags,
	}), nil
}

func mapListTagsError(err error) error {
	if errors.Is(err, communitymodel.ErrInvalidTagCategory) {
		return connect.NewError(connect.CodeInvalidArgument, err)
	}
	return connect.NewError(connect.CodeInternal, err)
}

func newOptionalTagCategory(category communityv1.TagCategory) (*communitymodel.TagCategory, error) {
	switch category {
	case communityv1.TagCategory_TAG_CATEGORY_UNSPECIFIED:
		return nil, nil
	case communityv1.TagCategory_TAG_CATEGORY_FOOD:
		value := communitymodel.TagCategoryFood()
		return &value, nil
	case communityv1.TagCategory_TAG_CATEGORY_TOPIC:
		value := communitymodel.TagCategoryTopic()
		return &value, nil
	default:
		return nil, communitymodel.ErrInvalidTagCategory
	}
}

func newTagResponse(tag *communitymodel.Tag) *communityv1.Tag {
	return &communityv1.Tag{
		Id:       tag.ID().Value(),
		Category: toProtoTagCategory(tag.Category()),
		Name:     tag.Name().Value(),
	}
}

func toProtoTagCategory(category communitymodel.TagCategory) communityv1.TagCategory {
	switch {
	case category.Equal(communitymodel.TagCategoryFood()):
		return communityv1.TagCategory_TAG_CATEGORY_FOOD
	case category.Equal(communitymodel.TagCategoryTopic()):
		return communityv1.TagCategory_TAG_CATEGORY_TOPIC
	default:
		return communityv1.TagCategory_TAG_CATEGORY_UNSPECIFIED
	}
}
