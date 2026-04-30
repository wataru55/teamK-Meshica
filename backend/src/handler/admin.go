package handler

import (
	"context"
	"errors"

	"connectrpc.com/connect"
	adminv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/admin/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/admin/v1/adminv1connect"
	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var adminHandlerTracer = otel.Tracer("backend/src/handler/admin")

type AdminHandler struct {
	adminv1connect.UnimplementedAdminServiceHandler
	listUsersUseCase            usecase.ListUsersUseCase
	searchUsersUseCase          usecase.SearchUsersUseCase
	updateUserActivationUseCase usecase.UpdateUserActivationUseCase
	authenticatedUserResolver   authhandler.AuthenticatedUserResolver
}

func NewAdminHandler(
	listUsersUseCase usecase.ListUsersUseCase,
	searchUsersUseCase usecase.SearchUsersUseCase,
	updateUserActivationUseCase usecase.UpdateUserActivationUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
) *AdminHandler {
	return &AdminHandler{
		listUsersUseCase:            listUsersUseCase,
		searchUsersUseCase:          searchUsersUseCase,
		updateUserActivationUseCase: updateUserActivationUseCase,
		authenticatedUserResolver:   authenticatedUserResolver,
	}
}

func (h *AdminHandler) ListUsers(
	ctx context.Context,
	req *connect.Request[adminv1.ListUsersRequest],
) (*connect.Response[adminv1.ListUsersResponse], error) {
	ctx, span := adminHandlerTracer.Start(ctx, "AdminHandler.ListUsers")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.admin.v1.AdminService"),
		attribute.String("rpc.method", "ListUsers"),
	)

	executorUserID, err := h.resolveExecutorUserID(ctx, req)
	if err != nil {
		return nil, recordAdminConnectError(span, connect.CodeUnauthenticated, err)
	}
	span.SetAttributes(attribute.String("meshica.executor_user_id", executorUserID.Value()))

	profiles, err := h.listUsersUseCase.Execute(ctx, usecase.ListUsersInput{
		ExecutorUserID: executorUserID,
	})
	if err != nil {
		mappedErr := mapAdminUseCaseError(err)
		span.RecordError(mappedErr)
		span.SetStatus(codes.Error, mappedErr.Error())
		return nil, mappedErr
	}
	span.SetAttributes(attribute.Int("meshica.user_count", len(profiles)))

	return connect.NewResponse(&adminv1.ListUsersResponse{
		Users: newAdminUserResponses(profiles),
	}), nil
}

func (h *AdminHandler) SearchUsers(
	ctx context.Context,
	req *connect.Request[adminv1.SearchUsersRequest],
) (*connect.Response[adminv1.SearchUsersResponse], error) {
	ctx, span := adminHandlerTracer.Start(ctx, "AdminHandler.SearchUsers")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.admin.v1.AdminService"),
		attribute.String("rpc.method", "SearchUsers"),
	)

	executorUserID, err := h.resolveExecutorUserID(ctx, req)
	if err != nil {
		return nil, recordAdminConnectError(span, connect.CodeUnauthenticated, err)
	}
	span.SetAttributes(attribute.String("meshica.executor_user_id", executorUserID.Value()))

	input, err := newSearchUsersInput(req.Msg, executorUserID)
	if err != nil {
		return nil, recordAdminConnectError(span, connect.CodeInvalidArgument, err)
	}

	profiles, err := h.searchUsersUseCase.Execute(ctx, input)
	if err != nil {
		mappedErr := mapAdminUseCaseError(err)
		span.RecordError(mappedErr)
		span.SetStatus(codes.Error, mappedErr.Error())
		return nil, mappedErr
	}
	span.SetAttributes(attribute.Int("meshica.user_count", len(profiles)))

	return connect.NewResponse(&adminv1.SearchUsersResponse{
		Users: newAdminUserResponses(profiles),
	}), nil
}

func (h *AdminHandler) UpdateUserActivation(
	ctx context.Context,
	req *connect.Request[adminv1.UpdateUserActivationRequest],
) (*connect.Response[adminv1.UpdateUserActivationResponse], error) {
	ctx, span := adminHandlerTracer.Start(ctx, "AdminHandler.UpdateUserActivation")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.admin.v1.AdminService"),
		attribute.String("rpc.method", "UpdateUserActivation"),
		attribute.String("meshica.target_user_id", req.Msg.GetUserId()),
		attribute.Bool("meshica.is_active", req.Msg.GetIsActive()),
	)

	executorUserID, err := h.resolveExecutorUserID(ctx, req)
	if err != nil {
		return nil, recordAdminConnectError(span, connect.CodeUnauthenticated, err)
	}
	span.SetAttributes(attribute.String("meshica.executor_user_id", executorUserID.Value()))

	targetUserID, err := adminmodel.NewUserID(req.Msg.GetUserId())
	if err != nil {
		return nil, recordAdminConnectError(span, connect.CodeInvalidArgument, err)
	}

	err = h.updateUserActivationUseCase.Execute(ctx, usecase.UpdateUserActivationInput{
		ExecutorUserID: executorUserID,
		UserID:         targetUserID,
		IsActive:       adminmodel.NewActiveStatus(req.Msg.GetIsActive()),
	})
	if err != nil {
		mappedErr := mapAdminUseCaseError(err)
		span.RecordError(mappedErr)
		span.SetStatus(codes.Error, mappedErr.Error())
		return nil, mappedErr
	}

	return connect.NewResponse(&adminv1.UpdateUserActivationResponse{}), nil
}

func (h *AdminHandler) resolveExecutorUserID(
	ctx context.Context,
	req connect.AnyRequest,
) (adminmodel.UserID, error) {
	loginUserID, err := h.authenticatedUserResolver.Resolve(ctx, req.Header())
	if err != nil {
		return adminmodel.UserID{}, err
	}
	return adminmodel.NewUserID(loginUserID.Value())
}

func newSearchUsersInput(
	req *adminv1.SearchUsersRequest,
	executorUserID adminmodel.UserID,
) (usecase.SearchUsersInput, error) {
	input := usecase.SearchUsersInput{
		ExecutorUserID: executorUserID,
	}

	switch search := req.GetSearch().(type) {
	case *adminv1.SearchUsersRequest_UserId:
		userID, err := adminmodel.NewUserID(search.UserId)
		if err != nil {
			return usecase.SearchUsersInput{}, err
		}
		input.UserID = &userID
	case *adminv1.SearchUsersRequest_Email:
		email, err := adminmodel.NewEmail(search.Email)
		if err != nil {
			return usecase.SearchUsersInput{}, err
		}
		input.Email = &email
	case *adminv1.SearchUsersRequest_Name:
		name, err := adminmodel.NewUserName(search.Name)
		if err != nil {
			return usecase.SearchUsersInput{}, err
		}
		input.Name = &name
	default:
		return usecase.SearchUsersInput{}, adminmodel.ErrUserSearchCriteriaRequired
	}

	return input, nil
}

func newAdminUserResponses(profiles []*adminmodel.UserProfile) []*adminv1.User {
	users := make([]*adminv1.User, 0, len(profiles))
	for _, profile := range profiles {
		if profile == nil || profile.User == nil {
			continue
		}
		users = append(users, newAdminUserResponse(profile))
	}
	return users
}

func newAdminUserResponse(profile *adminmodel.UserProfile) *adminv1.User {
	user := &adminv1.User{
		Id:       profile.User.ID().Value(),
		Name:     profile.User.Name().Value(),
		Email:    profile.User.Email().Value(),
		IsActive: profile.User.IsActive().Value(),
	}

	if profile.Organization != nil {
		user.Organization = &adminv1.Organization{
			OrganizationId: profile.Organization.ID().Value(),
			Name:           profile.Organization.Name().Value(),
		}
	}

	return user
}

func mapAdminUseCaseError(err error) error {
	switch {
	case errors.Is(err, adminmodel.ErrAdminPermissionDenied):
		return connect.NewError(connect.CodePermissionDenied, err)
	case errors.Is(err, adminmodel.ErrAdminExecutorNotFound):
		return connect.NewError(connect.CodeUnauthenticated, err)
	case errors.Is(err, adminmodel.ErrManagedUserNotFound):
		return connect.NewError(connect.CodeNotFound, err)
	case errors.Is(err, adminmodel.ErrUserSearchCriteriaRequired):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, adminmodel.ErrUserActivationAlreadySet):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	default:
		return connect.NewError(connect.CodeInternal, err)
	}
}

func recordAdminConnectError(span trace.Span, code connect.Code, err error) error {
	connectErr := connect.NewError(code, err)
	span.RecordError(connectErr)
	span.SetStatus(codes.Error, connectErr.Error())
	return connectErr
}
