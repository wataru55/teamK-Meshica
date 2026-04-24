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
)

type UserHandler struct {
	communityv1connect.UnimplementedUserServiceHandler
	getUserProfileUseCase  usecase.GetUserProfileUseCase
	updateMyProfileUseCase usecase.UpdateMyProfileUseCase
	loginUserIDResolver    LoginUserIDResolver
	avatarURLBuilder       AvatarURLBuilder
}

func NewUserHandler(
	getUserProfileUseCase usecase.GetUserProfileUseCase,
	updateMyProfileUseCase usecase.UpdateMyProfileUseCase,
	loginUserIDResolver LoginUserIDResolver,
	avatarURLBuilder AvatarURLBuilder,
) *UserHandler {
	if avatarURLBuilder == nil {
		avatarURLBuilder = NewAvatarURLBuilder("")
	}

	return &UserHandler{
		getUserProfileUseCase:  getUserProfileUseCase,
		updateMyProfileUseCase: updateMyProfileUseCase,
		loginUserIDResolver:    loginUserIDResolver,
		avatarURLBuilder:       avatarURLBuilder,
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
		User:        h.newUserResponse(profile),
		IsLoginUser: loginUserID != "" && loginUserID == profile.User.ID().Value(),
	})

	return response, nil
}

func mapGetUserProfileError(err error) error {
	if errors.Is(err, communitymodel.ErrUserProfileNotFound) {
		return connect.NewError(connect.CodeNotFound, err)
	}

	return connect.NewError(connect.CodeInternal, err)
}

func (h *UserHandler) UpdateMyProfile(
	ctx context.Context,
	req *connect.Request[communityv1.UpdateMyProfileRequest],
) (*connect.Response[communityv1.UpdateMyProfileResponse], error) {
	loginUserID, err := h.loginUserIDResolver.Resolve(req.Header())
	if err != nil {
		return nil, connect.NewError(connect.CodeUnauthenticated, err)
	}
	if strings.TrimSpace(loginUserID) == "" {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("login user id is required"))
	}

	name, err := newOptionalUserName(req.Msg.Name)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}

	bio, err := newOptionalUserBio(req.Msg.Bio)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}

	profile, err := h.updateMyProfileUseCase.Execute(ctx, usecase.UpdateMyProfileInput{
		UserID: communitymodel.NewUserID(loginUserID),
		Name:   name,
		Bio:    bio,
	})
	if err != nil {
		return nil, mapUpdateMyProfileError(err)
	}

	return connect.NewResponse(&communityv1.UpdateMyProfileResponse{
		User: h.newUserResponse(profile),
	}), nil
}

func mapUpdateMyProfileError(err error) error {
	switch {
	case errors.Is(err, communitymodel.ErrUserNotFound):
		return connect.NewError(connect.CodeNotFound, err)
	case errors.Is(err, communitymodel.ErrInactiveUserProfileUpdate):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	default:
		return connect.NewError(connect.CodeInternal, err)
	}
}

func newOptionalUserName(value *string) (*communitymodel.UserName, error) {
	if value == nil {
		return nil, nil
	}

	userName, err := communitymodel.NewUserName(*value)
	if err != nil {
		return nil, err
	}

	return &userName, nil
}

func newOptionalUserBio(value *string) (*communitymodel.UserBio, error) {
	if value == nil {
		return nil, nil
	}

	userBio, err := communitymodel.NewUserBio(*value)
	if err != nil {
		return nil, err
	}

	return &userBio, nil
}

func (h *UserHandler) newUserResponse(profile *communitymodel.UserProfile) *communityv1.User {
	response := &communityv1.User{
		UserId: profile.User.ID().Value(),
		Name:   profile.User.Name().Value(),
	}

	if profile.Organization != nil {
		response.Organization = &communityv1.Organization{
			Id:      profile.Organization.ID().Value(),
			OrgName: profile.Organization.Name().Value(),
		}
	}

	if bio := profile.User.Bio(); bio != nil {
		value := bio.Value()
		response.Bio = &value
	}

	if avatarPath := profile.User.AvatarPath(); avatarPath != nil {
		value := h.avatarURLBuilder.Build(avatarPath.Value())
		response.AvatarUrl = &value
	}

	return response
}
