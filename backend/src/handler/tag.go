package handler

import (
	"context"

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

	output, err := h.listTagsUseCase.Execute(ctx, usecase.ListTagsInput{})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	protoTags := make([]*communityv1.Tag, 0, len(output.Tags))
	for _, tag := range output.Tags {
		protoTags = append(protoTags, newTagResponse(tag))
	}

	return connect.NewResponse(&communityv1.ListTagsResponse{
		Tags: protoTags,
	}), nil
}

func newTagResponse(tag *communitymodel.Tag) *communityv1.Tag {
	return &communityv1.Tag{
		Id:   tag.ID().Value(),
		Name: tag.Name().Value(),
	}
}
