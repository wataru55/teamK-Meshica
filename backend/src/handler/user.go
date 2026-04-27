package handler

import (
	"context"
	"errors"

	"connectrpc.com/connect"
	communityv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1/communityv1connect"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var userHandlerTracer = otel.Tracer("backend/src/handler/user")

type UserHandler struct {
	communityv1connect.UnimplementedUserServiceHandler
	getUserProfileUseCase  usecase.GetUserProfileUseCase
	updateMyProfileUseCase usecase.UpdateMyProfileUseCase
	authenticatedUserResolver authhandler.AuthenticatedUserResolver
	avatarURLBuilder       AvatarURLBuilder
}

func NewUserHandler(
	getUserProfileUseCase usecase.GetUserProfileUseCase,
	updateMyProfileUseCase usecase.UpdateMyProfileUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
	avatarURLBuilder AvatarURLBuilder,
) *UserHandler {
	if avatarURLBuilder == nil {
		avatarURLBuilder = NewAvatarURLBuilder("")
	}

	return &UserHandler{
		getUserProfileUseCase:    getUserProfileUseCase,
		updateMyProfileUseCase:   updateMyProfileUseCase,
		authenticatedUserResolver: authenticatedUserResolver,
		avatarURLBuilder:         avatarURLBuilder,
	}
}

func (h *UserHandler) GetUserProfile(
	ctx context.Context,
	req *connect.Request[communityv1.GetUserProfileRequest],
) (*connect.Response[communityv1.GetUserProfileResponse], error) {
	ctx, span := userHandlerTracer.Start(ctx, "UserHandler.GetUserProfile")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.community.v1.UserService"),
		attribute.String("rpc.method", "GetUserProfile"),
		attribute.String("meshica.request_user_id", req.Msg.GetUserId()),
	)

	requestUserID, err := communitymodel.NewUserID(req.Msg.GetUserId())
	if err != nil {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, err)
	}

	loginUserVO, err := h.authenticatedUserResolver.Resolve(ctx, req.Header())
	if err != nil {
		return nil, recordConnectError(span, connect.CodeUnauthenticated, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", loginUserVO.Value()))

	profile, err := h.getUserProfileUseCase.Execute(ctx, usecase.GetUserProfileInput{
		LoginUserID: loginUserVO,
		UserID:      requestUserID,
	})
	if err != nil {
		mappedErr := mapGetUserProfileError(err)
		span.RecordError(mappedErr)
		span.SetStatus(codes.Error, mappedErr.Error())
		return nil, mappedErr
	}
	span.SetAttributes(
		attribute.String("meshica.profile_user_id", profile.User.ID().Value()),
		attribute.Bool("meshica.is_login_user", loginUserVO.Equal(profile.User.ID())),
	)

	response := connect.NewResponse(&communityv1.GetUserProfileResponse{
		User:        h.newUserResponse(profile),
		IsLoginUser: loginUserVO.Equal(profile.User.ID()),
	})

	return response, nil
}

func recordConnectError(span trace.Span, code connect.Code, err error) error {
	connectErr := connect.NewError(code, err)
	span.RecordError(connectErr)
	span.SetStatus(codes.Error, connectErr.Error())
	return connectErr
}

func mapGetUserProfileError(err error) error {
	if errors.Is(err, communitymodel.ErrUserProfileNotFound) {
		return connect.NewError(connect.CodeNotFound, err)
	}
	if errors.Is(err, communitymodel.ErrUserProfileForbidden) {
		return connect.NewError(connect.CodePermissionDenied, err)
	}
	if errors.Is(err, communitymodel.ErrUserNotFound) {
		return connect.NewError(connect.CodeUnauthenticated, err)
	}

	return connect.NewError(connect.CodeInternal, err)
}

func (h *UserHandler) UpdateMyProfile(
	ctx context.Context,
	req *connect.Request[communityv1.UpdateMyProfileRequest],
) (*connect.Response[communityv1.UpdateMyProfileResponse], error) {
	ctx, span := userHandlerTracer.Start(ctx, "UserHandler.UpdateMyProfile")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.community.v1.UserService"),
		attribute.String("rpc.method", "UpdateMyProfile"),
		attribute.Bool("meshica.has_name", req.Msg.Name != nil),
		attribute.Bool("meshica.has_bio", req.Msg.Bio != nil),
	)

	loginUserVO, err := h.authenticatedUserResolver.Resolve(ctx, req.Header())
	if err != nil {
		return nil, recordConnectError(span, connect.CodeUnauthenticated, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", loginUserVO.Value()))

	name, err := newOptionalUserName(req.Msg.Name)
	if err != nil {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, err)
	}

	bio, err := newOptionalUserBio(req.Msg.Bio)
	if err != nil {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, err)
	}

	tagIDs, err := newOptionalTagIDs(req.Msg.TagIds)
	if err != nil {
		return nil, recordConnectError(span, connect.CodeInvalidArgument, err)
	}

	profile, err := h.updateMyProfileUseCase.Execute(ctx, usecase.UpdateMyProfileInput{
		UserID: loginUserVO,
		Name:   name,
		Bio:    bio,
		TagIDs: tagIDs,
	})
	if err != nil {
		mappedErr := mapUpdateMyProfileError(err)
		span.RecordError(mappedErr)
		span.SetStatus(codes.Error, mappedErr.Error())
		return nil, mappedErr
	}
	span.SetAttributes(
		attribute.String("meshica.profile_user_id", profile.User.ID().Value()),
		attribute.String("meshica.organization_id", profile.User.OrganizationID().Value()),
	)

	return connect.NewResponse(&communityv1.UpdateMyProfileResponse{
		User: h.newUserResponse(profile),
	}), nil
}

func mapUpdateMyProfileError(err error) error {
	switch {
	case errors.Is(err, communitymodel.ErrUserNotFound):
		return connect.NewError(connect.CodeNotFound, err)
	case errors.Is(err, communitymodel.ErrInactiveUserProfileUpdate),
		errors.Is(err, communitymodel.ErrInactiveUserTagUpdate):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, communitymodel.ErrTagNotFound),
		errors.Is(err, communitymodel.ErrTooManyUserTags),
		errors.Is(err, communitymodel.ErrDuplicateUserTag):
		return connect.NewError(connect.CodeInvalidArgument, err)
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

func newOptionalTagIDs(list *communityv1.TagIdList) (*[]communitymodel.TagID, error) {
	if list == nil {
		return nil, nil
	}

	ids := make([]communitymodel.TagID, 0, len(list.GetTagIds()))
	for _, raw := range list.GetTagIds() {
		id, err := communitymodel.NewTagID(raw)
		if err != nil {
			return nil, err
		}
		ids = append(ids, id)
	}

	return &ids, nil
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
