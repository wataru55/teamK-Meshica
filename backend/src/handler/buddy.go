package handler

import (
	"context"
	"errors"
	"net/http"
	"strings"

	"connectrpc.com/connect"
	buddyv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/buddy/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/buddy/v1/buddyv1connect"
	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"github.com/google/uuid"
)

type BuddyHandler struct {
	buddyv1connect.UnimplementedBuddyServiceHandler
	createBuddyUseCase   usecase.CreateBuddyUseCase
	deleteMyBuddyUseCase usecase.DeleteMyBuddyUseCase
	getMyBuddyUseCase    usecase.GetMyBuddyUseCase
	loginUserIDResolver  LoginUserIDResolver
}

func NewBuddyHandler(
	createBuddyUseCase usecase.CreateBuddyUseCase,
	deleteMyBuddyUseCase usecase.DeleteMyBuddyUseCase,
	getMyBuddyUseCase usecase.GetMyBuddyUseCase,
	loginUserIDResolver LoginUserIDResolver,
) *BuddyHandler {
	return &BuddyHandler{
		createBuddyUseCase:   createBuddyUseCase,
		deleteMyBuddyUseCase: deleteMyBuddyUseCase,
		getMyBuddyUseCase:    getMyBuddyUseCase,
		loginUserIDResolver:  loginUserIDResolver,
	}
}

func (h *BuddyHandler) CreateBuddy(
	ctx context.Context,
	req *connect.Request[buddyv1.CreateBuddyRequest],
) (*connect.Response[buddyv1.CreateBuddyResponse], error) {
	loginUserID, err := h.resolveLoginUserID(req.Header())
	if err != nil {
		return nil, err
	}
	if strings.TrimSpace(req.Msg.GetBuddyUserId()) == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("buddy_user_id is required"))
	}

	buddy, err := h.createBuddyUseCase.Execute(ctx, usecase.CreateBuddyInput{
		BuddyID:     buddymodel.NewBuddyID(uuid.NewString()),
		MyUserID:    buddymodel.NewUserID(loginUserID.Value()),
		BuddyUserID: buddymodel.NewUserID(req.Msg.GetBuddyUserId()),
	})
	if err != nil {
		return nil, mapBuddyError(err)
	}

	buddyUserID, err := buddy.BuddyUserIDOf(buddymodel.NewUserID(loginUserID.Value()))
	if err != nil {
		return nil, mapBuddyError(err)
	}

	return connect.NewResponse(&buddyv1.CreateBuddyResponse{
		Buddy: newBuddyResponse(buddy, &buddyUserID),
	}), nil
}

func (h *BuddyHandler) DeleteMyBuddy(
	ctx context.Context,
	req *connect.Request[buddyv1.DeleteMyBuddyRequest],
) (*connect.Response[buddyv1.DeleteMyBuddyResponse], error) {
	loginUserID, err := h.resolveLoginUserID(req.Header())
	if err != nil {
		return nil, err
	}

	if err := h.deleteMyBuddyUseCase.Execute(ctx, buddymodel.NewUserID(loginUserID.Value())); err != nil {
		return nil, mapBuddyError(err)
	}

	return connect.NewResponse(&buddyv1.DeleteMyBuddyResponse{}), nil
}

func (h *BuddyHandler) GetMyBuddy(
	ctx context.Context,
	req *connect.Request[buddyv1.GetMyBuddyRequest],
) (*connect.Response[buddyv1.GetMyBuddyResponse], error) {
	loginUserID, err := h.resolveLoginUserID(req.Header())
	if err != nil {
		return nil, err
	}

	output, err := h.getMyBuddyUseCase.Execute(ctx, buddymodel.NewUserID(loginUserID.Value()))
	if err != nil {
		return nil, mapBuddyError(err)
	}

	res := &buddyv1.GetMyBuddyResponse{
		HasBuddy: output.HasBuddy,
	}
	if output.HasBuddy && output.Buddy != nil && output.BuddyUserID != nil {
		res.Buddy = newBuddyResponse(output.Buddy, output.BuddyUserID)
	}

	return connect.NewResponse(res), nil
}

func (h *BuddyHandler) resolveLoginUserID(header http.Header) (buddymodel.UserID, error) {
	loginUserID, err := h.loginUserIDResolver.Resolve(header)
	if err != nil {
		return buddymodel.UserID{}, connect.NewError(connect.CodeUnauthenticated, err)
	}
	if strings.TrimSpace(loginUserID) == "" {
		return buddymodel.UserID{}, connect.NewError(connect.CodeUnauthenticated, errors.New("login user id is required"))
	}
	return buddymodel.NewUserID(loginUserID), nil
}

func mapBuddyError(err error) error {
	switch {
	case errors.Is(err, buddymodel.ErrDuplicatedBuddyMember):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, communitymodel.ErrUserNotFound):
		return connect.NewError(connect.CodeNotFound, err)
	case errors.Is(err, usecase.ErrBuddyAlreadyExists):
		return connect.NewError(connect.CodeAlreadyExists, err)
	case errors.Is(err, usecase.ErrBuddyOperationNotAllowedWhileWaiting):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, buddymodel.ErrUserNotInBuddy):
		return connect.NewError(connect.CodeInternal, err)
	default:
		return connect.NewError(connect.CodeInternal, err)
	}
}

func newBuddyResponse(buddy *buddymodel.Buddy, buddyUserID *buddymodel.UserID) *buddyv1.Buddy {
	res := &buddyv1.Buddy{}
	if buddy != nil {
		res.BuddyId = buddy.ID().Value()
	}
	if buddyUserID != nil {
		res.BuddyUserId = buddyUserID.Value()
	}
	return res
}
