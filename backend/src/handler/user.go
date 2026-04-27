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
	"google.golang.org/protobuf/types/known/timestamppb"
)

var userHandlerTracer = otel.Tracer("backend/src/handler/user")

type UserHandler struct {
	communityv1connect.UnimplementedUserServiceHandler
	getUserProfileUseCase         usecase.GetUserProfileUseCase
	updateMyProfileUseCase        usecase.UpdateMyProfileUseCase
	createMyAvatarUploadUseCase   usecase.CreateMyAvatarUploadUseCase
	finalizeMyAvatarUploadUseCase usecase.FinalizeMyAvatarUploadUseCase
	authenticatedUserResolver     authhandler.AuthenticatedUserResolver
	avatarURLBuilder              AvatarURLBuilder
}

func NewUserHandler(
	getUserProfileUseCase usecase.GetUserProfileUseCase,
	updateMyProfileUseCase usecase.UpdateMyProfileUseCase,
	createMyAvatarUploadUseCase usecase.CreateMyAvatarUploadUseCase,
	finalizeMyAvatarUploadUseCase usecase.FinalizeMyAvatarUploadUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
	avatarURLBuilder AvatarURLBuilder,
) *UserHandler {
	if avatarURLBuilder == nil {
		avatarURLBuilder = NewAvatarURLBuilder("")
	}

	return &UserHandler{
		getUserProfileUseCase:         getUserProfileUseCase,
		updateMyProfileUseCase:        updateMyProfileUseCase,
		createMyAvatarUploadUseCase:   createMyAvatarUploadUseCase,
		finalizeMyAvatarUploadUseCase: finalizeMyAvatarUploadUseCase,
		authenticatedUserResolver:     authenticatedUserResolver,
		avatarURLBuilder:              avatarURLBuilder,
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

func (h *UserHandler) CreateMyAvatarUpload(
	ctx context.Context,
	req *connect.Request[communityv1.CreateMyAvatarUploadRequest],
) (*connect.Response[communityv1.CreateMyAvatarUploadResponse], error) {
	ctx, span := userHandlerTracer.Start(ctx, "UserHandler.CreateMyAvatarUpload")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.community.v1.UserService"),
		attribute.String("rpc.method", "CreateMyAvatarUpload"),
		attribute.String("meshica.content_type", req.Msg.GetContentType()),
		attribute.Int64("meshica.size_bytes", int64(req.Msg.GetSizeBytes())),
	)

	loginUserVO, err := h.authenticatedUserResolver.Resolve(ctx, req.Header())
	if err != nil {
		return nil, recordConnectError(span, connect.CodeUnauthenticated, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", loginUserVO.Value()))

	output, err := h.createMyAvatarUploadUseCase.Execute(ctx, usecase.CreateMyAvatarUploadInput{
		UserID:      loginUserVO,
		Filename:    req.Msg.GetFilename(),
		ContentType: req.Msg.GetContentType(),
		SizeBytes:   req.Msg.GetSizeBytes(),
	})
	if err != nil {
		mappedErr := mapCreateMyAvatarUploadError(err)
		span.RecordError(mappedErr)
		span.SetStatus(codes.Error, mappedErr.Error())
		return nil, mappedErr
	}
	span.SetAttributes(attribute.String("meshica.object_key", output.ObjectKey))

	return connect.NewResponse(&communityv1.CreateMyAvatarUploadResponse{
		PresignedPostUrl:   output.PresignedPostURL,
		FormFields:         output.FormFields,
		ObjectKey:          output.ObjectKey,
		ExpiresAt:          timestamppb.New(output.ExpiresAt),
		MaxSizeBytes:       output.MaxSizeBytes,
		AllowedContentType: output.AllowedContentType,
	}), nil
}

func mapCreateMyAvatarUploadError(err error) error {
	switch {
	case errors.Is(err, usecase.ErrAvatarUploadContentTypeRequired):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, usecase.ErrAvatarUploadContentTypeNotAllowed):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, usecase.ErrAvatarUploadSizeRequired):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, usecase.ErrAvatarUploadSizeTooLarge):
		return connect.NewError(connect.CodeInvalidArgument, err)
	default:
		return connect.NewError(connect.CodeInternal, err)
	}
}

func (h *UserHandler) FinalizeMyAvatarUpload(
	ctx context.Context,
	req *connect.Request[communityv1.FinalizeMyAvatarUploadRequest],
) (*connect.Response[communityv1.FinalizeMyAvatarUploadResponse], error) {
	ctx, span := userHandlerTracer.Start(ctx, "UserHandler.FinalizeMyAvatarUpload")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.community.v1.UserService"),
		attribute.String("rpc.method", "FinalizeMyAvatarUpload"),
		attribute.String("meshica.object_key", req.Msg.GetObjectKey()),
	)

	loginUserVO, err := h.authenticatedUserResolver.Resolve(ctx, req.Header())
	if err != nil {
		return nil, recordConnectError(span, connect.CodeUnauthenticated, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", loginUserVO.Value()))

	profile, err := h.finalizeMyAvatarUploadUseCase.Execute(ctx, usecase.FinalizeMyAvatarUploadInput{
		UserID:    loginUserVO,
		ObjectKey: req.Msg.GetObjectKey(),
	})
	if err != nil {
		mappedErr := mapFinalizeMyAvatarUploadError(err)
		span.RecordError(mappedErr)
		span.SetStatus(codes.Error, mappedErr.Error())
		return nil, mappedErr
	}
	span.SetAttributes(attribute.String("meshica.profile_user_id", profile.User.ID().Value()))

	return connect.NewResponse(&communityv1.FinalizeMyAvatarUploadResponse{
		User: h.newUserResponse(profile),
	}), nil
}

func mapFinalizeMyAvatarUploadError(err error) error {
	switch {
	case errors.Is(err, usecase.ErrAvatarUploadObjectKeyRequired):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, usecase.ErrAvatarUploadObjectKeyForbidden):
		return connect.NewError(connect.CodePermissionDenied, err)
	case errors.Is(err, usecase.ErrAvatarUploadObjectNotFound):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, usecase.ErrAvatarUploadObjectInvalid):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, communitymodel.ErrInactiveUserProfileUpdate):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, communitymodel.ErrUserNotFound):
		return connect.NewError(connect.CodeNotFound, err)
	default:
		return connect.NewError(connect.CodeInternal, err)
	}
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

	profile, err := h.updateMyProfileUseCase.Execute(ctx, usecase.UpdateMyProfileInput{
		UserID: loginUserVO,
		Name:   name,
		Bio:    bio,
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
