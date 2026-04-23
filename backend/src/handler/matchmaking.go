package handler

import (
	"context"
	"errors"
	"net/http"
	"strings"
	"time"

	"connectrpc.com/connect"
	matchmakingv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1/matchmakingv1connect"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"google.golang.org/protobuf/types/known/timestamppb"
)

const matchmakingPollInterval = 5 * time.Second

type MatchmakingHandler struct {
	matchmakingv1connect.UnimplementedMatchmakingServiceHandler
	getStatusUseCase           usecase.GetMyMatchmakingStatusUseCase
	getWaitingUserCountUseCase usecase.GetWaitingUserCountUseCase
	startMatchmakingUseCase    usecase.StartMatchmakingUseCase
	cancelMatchmakingUseCase   usecase.CancelMatchmakingUseCase
	loginUserIDResolver        LoginUserIDResolver
}

func NewMatchmakingHandler(
	getStatusUseCase usecase.GetMyMatchmakingStatusUseCase,
	getWaitingUserCountUseCase usecase.GetWaitingUserCountUseCase,
	startMatchmakingUseCase usecase.StartMatchmakingUseCase,
	cancelMatchmakingUseCase usecase.CancelMatchmakingUseCase,
	loginUserIDResolver LoginUserIDResolver,
) *MatchmakingHandler {
	return &MatchmakingHandler{
		getStatusUseCase:           getStatusUseCase,
		getWaitingUserCountUseCase: getWaitingUserCountUseCase,
		startMatchmakingUseCase:    startMatchmakingUseCase,
		cancelMatchmakingUseCase:   cancelMatchmakingUseCase,
		loginUserIDResolver:        loginUserIDResolver,
	}
}

func (h *MatchmakingHandler) GetMyMatchmakingStatus(
	ctx context.Context,
	req *connect.Request[matchmakingv1.GetMyMatchmakingStatusRequest],
) (*connect.Response[matchmakingv1.GetMyMatchmakingStatusResponse], error) {
	userID, err := h.resolveLoginUserID(req.Header())
	if err != nil {
		return nil, err
	}

	status, err := h.getStatusUseCase.Execute(ctx, userID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&matchmakingv1.GetMyMatchmakingStatusResponse{
		Status: status,
	}), nil
}

func (h *MatchmakingHandler) StartMatchmaking(
	ctx context.Context,
	req *connect.Request[matchmakingv1.StartMatchmakingRequest],
	stream *connect.ServerStream[matchmakingv1.StartMatchmakingResponse],
) error {
	userID, err := h.resolveLoginUserID(req.Header())
	if err != nil {
		return err
	}

	partyID, err := h.startMatchmakingUseCase.Execute(ctx, userID)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	if partyID != nil {
		return stream.Send(&matchmakingv1.StartMatchmakingResponse{PartyId: partyID.Value()})
	}

	ticker := time.NewTicker(matchmakingPollInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			return nil
		case <-ticker.C:
			partyID, err := h.startMatchmakingUseCase.Execute(ctx, userID)
			if err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
			if partyID == nil {
				continue
			}
			return stream.Send(&matchmakingv1.StartMatchmakingResponse{PartyId: partyID.Value()})
		}
	}
}

func (h *MatchmakingHandler) CancelMatchmaking(
	ctx context.Context,
	req *connect.Request[matchmakingv1.CancelMatchmakingRequest],
) (*connect.Response[matchmakingv1.CancelMatchmakingResponse], error) {
	userID, err := h.resolveLoginUserID(req.Header())
	if err != nil {
		return nil, err
	}

	if err := h.cancelMatchmakingUseCase.Execute(ctx, userID); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&matchmakingv1.CancelMatchmakingResponse{}), nil
}

func (h *MatchmakingHandler) SubscribeWaitingUserCount(
	ctx context.Context,
	_ *connect.Request[matchmakingv1.SubscribeWaitingUserCountRequest],
	stream *connect.ServerStream[matchmakingv1.SubscribeWaitingUserCountResponse],
) error {
	snapshot, err := h.getWaitingUserCountUseCase.Execute(ctx)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	if err := stream.Send(&matchmakingv1.SubscribeWaitingUserCountResponse{
		WaitingUserCount: snapshot.Count,
		CountedAt:        timestamppb.New(snapshot.CountedAt),
	}); err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}

	waitingUserCount := snapshot.Count

	ticker := time.NewTicker(matchmakingPollInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			return nil
		case <-ticker.C:
			snapshot, err := h.getWaitingUserCountUseCase.Execute(ctx)
			if err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
			if snapshot.Count == waitingUserCount {
				continue
			}

			waitingUserCount = snapshot.Count
			if err := stream.Send(&matchmakingv1.SubscribeWaitingUserCountResponse{
				WaitingUserCount: waitingUserCount,
				CountedAt:        timestamppb.New(snapshot.CountedAt),
			}); err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
		}
	}
}

func (h *MatchmakingHandler) resolveLoginUserID(header http.Header) (matchmakingmodel.UserID, error) {
	loginUserID, err := h.loginUserIDResolver.Resolve(header)
	if err != nil {
		return matchmakingmodel.UserID{}, connect.NewError(connect.CodeUnauthenticated, err)
	}
	if strings.TrimSpace(loginUserID) == "" {
		return matchmakingmodel.UserID{}, connect.NewError(connect.CodeUnauthenticated, errors.New("login user id is required"))
	}
	return matchmakingmodel.NewUserID(loginUserID), nil
}
