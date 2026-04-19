package handler

import (
	"context"
	"errors"
	"strings"

	"connectrpc.com/connect"
	communityv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1/communityv1connect"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	emptypb "google.golang.org/protobuf/types/known/emptypb"
)

type UserHandler struct {
	communityv1connect.UnimplementedUserServiceHandler
	getUserProfileUseCase usecase.GetUserProfileUseCase
	loginUserIDResolver   LoginUserIDResolver
}

func NewUserHandler(getUserProfileUseCase usecase.GetUserProfileUseCase, loginUserIDResolver LoginUserIDResolver) *UserHandler {
	return &UserHandler{
		getUserProfileUseCase: getUserProfileUseCase,
		loginUserIDResolver:   loginUserIDResolver,
	}
}

func (h *UserHandler) GetUserProfile(
	ctx context.Context,
	req *connect.Request[communityv1.GetUserProfileRequest],
) (*connect.Response[communityv1.GetUserProfileResponse], error) {
	if strings.TrimSpace(req.Msg.GetUserId()) == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("user_id is required"))
	}

	profile, err := h.getUserProfileUseCase.Execute(ctx, communitymodel.NewUserID(req.Msg.GetUserId()))
	if err != nil {
		return nil, mapGetUserProfileError(err)
	}

	loginUserID, err := h.loginUserIDResolver.Resolve(req.Header())
	if err != nil {
		return nil, connect.NewError(connect.CodeUnauthenticated, err)
	}

	response := connect.NewResponse(&communityv1.GetUserProfileResponse{
		User: &communityv1.User{
			UserId: profile.User.ID().Value(),
			Name:   profile.User.Name().Value(),
			Organization: &communityv1.Organization{
				Id:      profile.Organization.ID().Value(),
				OrgName: profile.Organization.Name().Value(),
			},
		},
		IsLoginUser: loginUserID != "" && loginUserID == profile.User.ID().Value(),
	})

	if bio := profile.User.Bio(); bio != nil {
		response.Msg.User.Bio = bio.Value()
	}

	if avatarPath := profile.User.AvatarPath(); avatarPath != nil {
		value := avatarPath.Value()
		response.Msg.User.AvatarPath = &value
	}

	return response, nil
}

func mapGetUserProfileError(err error) error {
	if errors.Is(err, communitymodel.ErrUserProfileNotFound) {
		return connect.NewError(connect.CodeNotFound, err)
	}

	return connect.NewError(connect.CodeInternal, err)
}

func (h *UserHandler) UpdateMyProfile(
	context.Context,
	*connect.Request[communityv1.UpdateMyProfileRequest],
) (*connect.Response[emptypb.Empty], error) {
	return nil, connect.NewError(connect.CodeUnimplemented, errors.New("public.community.v1.UserService.UpdateMyProfile is not implemented"))
}
