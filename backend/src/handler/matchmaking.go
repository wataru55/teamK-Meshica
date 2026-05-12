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
	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"github.com/google/uuid"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
	"google.golang.org/protobuf/types/known/timestamppb"
)

const (
	matchmakingPollInterval         = 5 * time.Second
	startMatchmakingV2WatchInterval = 1 * time.Second
)

var matchmakingHandlerTracer = otel.Tracer("backend/src/handler/matchmaking")

type MatchmakingHandler struct {
	matchmakingv1connect.UnimplementedMatchmakingServiceHandler
	getStatusUseCase               usecase.GetMyMatchmakingStatusUseCase
	getWaitingUserCountUseCase     usecase.GetWaitingUserCountUseCase
	startMatchmakingUseCase        usecase.StartMatchmakingUseCase
	startMatchmakingV2UseCase      usecase.StartMatchmakingV2UseCase
	cancelMatchmakingUseCase       usecase.CancelMatchmakingUseCase
	getMyBuddyInviteCodeUseCase    usecase.GetMyBuddyInviteCodeUseCase
	createBuddyByInviteCodeUseCase usecase.CreateBuddyByInviteCodeUseCase
	deleteMyBuddyUseCase           usecase.DeleteMyBuddyUseCase
	buddyStatusFailureUseCase      usecase.BuddyStatusFailureUseCase
	getStatusSnapshotUseCase       usecase.GetMyMatchmakingStatusSnapshotUseCase
	authenticatedUserResolver      authhandler.AuthenticatedUserResolver
}

func NewMatchmakingHandler(
	getStatusUseCase usecase.GetMyMatchmakingStatusUseCase,
	getWaitingUserCountUseCase usecase.GetWaitingUserCountUseCase,
	startMatchmakingUseCase usecase.StartMatchmakingUseCase,
	startMatchmakingV2UseCase usecase.StartMatchmakingV2UseCase,
	cancelMatchmakingUseCase usecase.CancelMatchmakingUseCase,
	getMyBuddyInviteCodeUseCase usecase.GetMyBuddyInviteCodeUseCase,
	createBuddyByInviteCodeUseCase usecase.CreateBuddyByInviteCodeUseCase,
	deleteMyBuddyUseCase usecase.DeleteMyBuddyUseCase,
	buddyStatusFailureUseCase usecase.BuddyStatusFailureUseCase,
	getStatusSnapshotUseCase usecase.GetMyMatchmakingStatusSnapshotUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
) *MatchmakingHandler {
	return &MatchmakingHandler{
		getStatusUseCase:               getStatusUseCase,
		getWaitingUserCountUseCase:     getWaitingUserCountUseCase,
		startMatchmakingUseCase:        startMatchmakingUseCase,
		startMatchmakingV2UseCase:      startMatchmakingV2UseCase,
		cancelMatchmakingUseCase:       cancelMatchmakingUseCase,
		getMyBuddyInviteCodeUseCase:    getMyBuddyInviteCodeUseCase,
		createBuddyByInviteCodeUseCase: createBuddyByInviteCodeUseCase,
		deleteMyBuddyUseCase:           deleteMyBuddyUseCase,
		buddyStatusFailureUseCase:      buddyStatusFailureUseCase,
		getStatusSnapshotUseCase:       getStatusSnapshotUseCase,
		authenticatedUserResolver:      authenticatedUserResolver,
	}
}

func (h *MatchmakingHandler) GetMyMatchmakingStatus(
	ctx context.Context,
	req *connect.Request[matchmakingv1.GetMyMatchmakingStatusRequest],
) (*connect.Response[matchmakingv1.GetMyMatchmakingStatusResponse], error) {
	userID, err := h.resolveLoginUserID(ctx, req.Header())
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
	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return err
	}

	requestedAt := time.Now()
	input := usecase.StartMatchmakingInput{
		UserID:      userID,
		RequestedAt: requestedAt,
	}

	partyID, err := h.startMatchmakingUseCase.Execute(ctx, input)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	if partyID != nil {
		return stream.Send(newStartMatchmakingResponse(partyID))
	}

	ticker := time.NewTicker(matchmakingPollInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			h.cancelMatchmakingOnStreamClose(userID)
			return nil
		case <-ticker.C:
			result, err := h.startMatchmakingUseCase.Watch(ctx, input)
			if err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
			if result.Canceled {
				return nil
			}
			if result.PartyID == nil {
				continue
			}
			return stream.Send(newStartMatchmakingResponse(result.PartyID))
		}
	}
}

func (h *MatchmakingHandler) StartMatchmakingV2(
	ctx context.Context,
	req *connect.Request[matchmakingv1.StartMatchmakingV2Request],
	stream *connect.ServerStream[matchmakingv1.StartMatchmakingResponse],
) error {
	ctx, span := matchmakingHandlerTracer.Start(ctx, "MatchmakingHandler.StartMatchmakingV2")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.matchmaking.v1.MatchmakingService"),
		attribute.String("rpc.method", "StartMatchmakingV2"),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return recordMatchmakingError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	requestedAt := time.Now()
	input := usecase.StartMatchmakingV2Input{
		UserID:      userID,
		RequestedAt: requestedAt,
		Latitude:    req.Msg.GetLatitude(),
		Longitude:   req.Msg.GetLongitude(),
	}

	partyID, err := h.startMatchmakingV2UseCase.Execute(ctx, input)
	if err != nil {
		mappedErr := mapBuddyError(err)
		return recordMatchmakingError(span, mappedErr)
	}
	if partyID != nil {
		span.SetAttributes(
			attribute.String("meshica.party_id", partyID.Value()),
			attribute.String("meshica.stream_outcome", "immediate_match"),
		)
		if err := stream.Send(newStartMatchmakingResponse(partyID)); err != nil {
			return recordConnectError(span, connect.CodeInternal, err)
		}
		return nil
	}

	ticker := time.NewTicker(startMatchmakingV2WatchInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			span.SetAttributes(attribute.String("meshica.stream_outcome", "client_closed"))
			h.cancelMatchmakingOnStreamClose(userID)
			return nil
		case <-ticker.C:
			result, err := h.startMatchmakingV2UseCase.Watch(ctx, input)
			if err != nil {
				return recordConnectError(span, connect.CodeInternal, err)
			}
			if result.Canceled {
				span.SetAttributes(attribute.String("meshica.stream_outcome", "canceled"))
				return nil
			}
			if result.PartyID == nil {
				continue
			}
			span.SetAttributes(
				attribute.String("meshica.party_id", result.PartyID.Value()),
				attribute.String("meshica.stream_outcome", "matched"),
			)
			if err := stream.Send(newStartMatchmakingResponse(result.PartyID)); err != nil {
				return recordConnectError(span, connect.CodeInternal, err)
			}
			return nil
		}
	}
}

func (h *MatchmakingHandler) CancelMatchmaking(
	ctx context.Context,
	req *connect.Request[matchmakingv1.CancelMatchmakingRequest],
) (*connect.Response[matchmakingv1.CancelMatchmakingResponse], error) {
	ctx, span := matchmakingHandlerTracer.Start(ctx, "MatchmakingHandler.CancelMatchmaking")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.matchmaking.v1.MatchmakingService"),
		attribute.String("rpc.method", "CancelMatchmaking"),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return nil, recordMatchmakingError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	if err := h.cancelMatchmakingUseCase.Execute(ctx, userID); err != nil {
		return nil, recordConnectError(span, connect.CodeInternal, err)
	}

	return connect.NewResponse(&matchmakingv1.CancelMatchmakingResponse{}), nil
}

func (h *MatchmakingHandler) SubscribeWaitingUserCount(
	ctx context.Context,
	req *connect.Request[matchmakingv1.SubscribeWaitingUserCountRequest],
	stream *connect.ServerStream[matchmakingv1.SubscribeWaitingUserCountResponse],
) error {
	input := usecase.GetWaitingUserCountInput{
		Latitude:  req.Msg.GetLatitude(),
		Longitude: req.Msg.GetLongitude(),
	}

	snapshot, err := h.getWaitingUserCountUseCase.Execute(ctx, input)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	if err := stream.Send(&matchmakingv1.SubscribeWaitingUserCountResponse{
		WaitingUserCount: snapshot.Count,
		CountedAt:        timestamppb.New(snapshot.CountedAt),
	}); err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}

	ticker := time.NewTicker(matchmakingPollInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			return nil
		case <-ticker.C:
			snapshot, err := h.getWaitingUserCountUseCase.Execute(ctx, input)
			if err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
			if err := stream.Send(&matchmakingv1.SubscribeWaitingUserCountResponse{
				WaitingUserCount: snapshot.Count,
				CountedAt:        timestamppb.New(snapshot.CountedAt),
			}); err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
		}
	}
}

func (h *MatchmakingHandler) SubscribeMyMatchmakingStatus(
	ctx context.Context,
	req *connect.Request[matchmakingv1.SubscribeMyMatchmakingStatusRequest],
	stream *connect.ServerStream[matchmakingv1.SubscribeMyMatchmakingStatusResponse],
) error {
	ctx, span := matchmakingHandlerTracer.Start(ctx, "MatchmakingHandler.SubscribeMyMatchmakingStatus")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.matchmaking.v1.MatchmakingService"),
		attribute.String("rpc.method", "SubscribeMyMatchmakingStatus"),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return recordMatchmakingError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))
	defer h.clearBuddyStatusFailureOnSubscribeClose(userID)

	if err := h.sendMyMatchmakingStatus(ctx, userID, stream); err != nil {
		return recordMatchmakingError(span, err)
	}

	ticker := time.NewTicker(matchmakingPollInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			span.SetAttributes(attribute.String("meshica.stream_outcome", "client_closed"))
			return nil
		case <-ticker.C:
			if err := h.sendMyMatchmakingStatus(ctx, userID, stream); err != nil {
				return recordMatchmakingError(span, err)
			}
		}
	}
}

func (h *MatchmakingHandler) CreateMyInviteCode(
	ctx context.Context,
	req *connect.Request[matchmakingv1.CreateMyInviteCodeRequest],
) (*connect.Response[matchmakingv1.CreateMyInviteCodeResponse], error) {
	ctx, span := matchmakingHandlerTracer.Start(ctx, "MatchmakingHandler.CreateMyInviteCode")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.matchmaking.v1.MatchmakingService"),
		attribute.String("rpc.method", "CreateMyInviteCode"),
		attribute.Bool("meshica.has_location", req.Msg.GetLatitude() != 0 || req.Msg.GetLongitude() != 0),
	)

	loginUserID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return nil, recordMatchmakingError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", loginUserID.Value()))

	output, err := h.getMyBuddyInviteCodeUseCase.Execute(ctx, usecase.GetMyBuddyInviteCodeInput{
		OwnerUserID: buddymodel.NewUserID(loginUserID.Value()),
		Latitude:    req.Msg.GetLatitude(),
		Longitude:   req.Msg.GetLongitude(),
	})
	if err != nil {
		mappedErr := mapBuddyError(err)
		return nil, recordMatchmakingError(span, mappedErr)
	}
	span.SetAttributes(attribute.Bool("meshica.has_invite_code", output.Code != ""))

	return connect.NewResponse(&matchmakingv1.CreateMyInviteCodeResponse{
		Code:      output.Code,
		ExpiresAt: timestamppb.New(output.ExpiresAt),
	}), nil
}

func (h *MatchmakingHandler) CreateBuddyByInviteCode(
	ctx context.Context,
	req *connect.Request[matchmakingv1.CreateBuddyByInviteCodeRequest],
) (*connect.Response[matchmakingv1.CreateBuddyByInviteCodeResponse], error) {
	ctx, span := matchmakingHandlerTracer.Start(ctx, "MatchmakingHandler.CreateBuddyByInviteCode")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.matchmaking.v1.MatchmakingService"),
		attribute.String("rpc.method", "CreateBuddyByInviteCode"),
		attribute.Bool("meshica.has_invite_code", strings.TrimSpace(req.Msg.GetCode()) != ""),
		attribute.Bool("meshica.has_location", req.Msg.GetLatitude() != 0 || req.Msg.GetLongitude() != 0),
	)

	loginUserID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return nil, recordMatchmakingError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", loginUserID.Value()))

	buddy, err := h.createBuddyByInviteCodeUseCase.Execute(ctx, usecase.CreateBuddyByInviteCodeInput{
		Code:      req.Msg.GetCode(),
		MyUserID:  buddymodel.NewUserID(loginUserID.Value()),
		BuddyID:   buddymodel.NewBuddyID(uuid.NewString()),
		Latitude:  req.Msg.GetLatitude(),
		Longitude: req.Msg.GetLongitude(),
	})
	if err != nil {
		mappedErr := mapBuddyError(err)
		return nil, recordMatchmakingError(span, mappedErr)
	}
	span.SetAttributes(attribute.String("meshica.buddy_id", buddy.ID().Value()))

	buddyUserID, err := buddy.BuddyUserIDOf(buddymodel.NewUserID(loginUserID.Value()))
	if err != nil {
		mappedErr := mapBuddyError(err)
		return nil, recordMatchmakingError(span, mappedErr)
	}
	span.SetAttributes(attribute.String("meshica.buddy_user_id", buddyUserID.Value()))

	return connect.NewResponse(&matchmakingv1.CreateBuddyByInviteCodeResponse{
		Buddy: newMatchmakingBuddyResponse(buddy, &buddyUserID),
	}), nil
}

// TODO: CreateBuddy RPC は招待コード方式への proto 変更で削除済み。
// 必要なら開発用 API として proto に戻すか、CreateBuddyByInviteCode 実装へ統合する。
//
// func (h *MatchmakingHandler) CreateBuddy(
// 	ctx context.Context,
// 	req *connect.Request[matchmakingv1.CreateBuddyRequest],
// ) (*connect.Response[matchmakingv1.CreateBuddyResponse], error) {
// 	loginUserID, err := h.resolveLoginUserID(req.Header())
// 	if err != nil {
// 		return nil, err
// 	}
// 	if strings.TrimSpace(req.Msg.GetBuddyUserId()) == "" {
// 		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("buddy_user_id is required"))
// 	}
//
// 	buddy, err := h.createBuddyUseCase.Execute(ctx, usecase.CreateBuddyInput{
// 		BuddyID:     buddymodel.NewBuddyID(uuid.NewString()),
// 		MyUserID:    buddymodel.NewUserID(loginUserID.Value()),
// 		BuddyUserID: buddymodel.NewUserID(req.Msg.GetBuddyUserId()),
// 	})
// 	if err != nil {
// 		return nil, mapBuddyError(err)
// 	}
//
// 	buddyUserID, err := buddy.BuddyUserIDOf(buddymodel.NewUserID(loginUserID.Value()))
// 	if err != nil {
// 		return nil, mapBuddyError(err)
// 	}
//
// 	return connect.NewResponse(&matchmakingv1.CreateBuddyResponse{
// 		Buddy: newMatchmakingBuddyResponse(buddy, &buddyUserID),
// 	}), nil
// }

func (h *MatchmakingHandler) DeleteMyBuddy(
	ctx context.Context,
	req *connect.Request[matchmakingv1.DeleteMyBuddyRequest],
) (*connect.Response[matchmakingv1.DeleteMyBuddyResponse], error) {
	ctx, span := matchmakingHandlerTracer.Start(ctx, "MatchmakingHandler.DeleteMyBuddy")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.matchmaking.v1.MatchmakingService"),
		attribute.String("rpc.method", "DeleteMyBuddy"),
	)

	loginUserID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return nil, recordMatchmakingError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", loginUserID.Value()))

	if err := h.deleteMyBuddyUseCase.Execute(ctx, buddymodel.NewUserID(loginUserID.Value())); err != nil {
		mappedErr := mapBuddyError(err)
		return nil, recordMatchmakingError(span, mappedErr)
	}

	return connect.NewResponse(&matchmakingv1.DeleteMyBuddyResponse{}), nil
}

func (h *MatchmakingHandler) sendMyMatchmakingStatus(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	stream *connect.ServerStream[matchmakingv1.SubscribeMyMatchmakingStatusResponse],
) error {
	ctx, span := matchmakingHandlerTracer.Start(ctx, "MatchmakingHandler.sendMyMatchmakingStatus")
	defer span.End()
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	res, err := h.getStatusSnapshotUseCase.Execute(ctx, userID)
	if err != nil {
		return recordConnectError(span, connect.CodeInternal, err)
	}
	span.SetAttributes(
		attribute.String("meshica.matchmaking_status", res.GetStatus().String()),
		attribute.String("meshica.buddy_status", res.GetBuddyStatus().String()),
		attribute.Bool("meshica.has_buddy", res.GetBuddy() != nil),
	)

	if err := stream.Send(res); err != nil {
		return recordConnectError(span, connect.CodeInternal, err)
	}
	return nil
}

func (h *MatchmakingHandler) clearBuddyStatusFailureOnSubscribeClose(userID matchmakingmodel.UserID) {
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	_ = h.buddyStatusFailureUseCase.Clear(ctx, buddymodel.NewUserID(userID.Value()))
}

func (h *MatchmakingHandler) cancelMatchmakingOnStreamClose(userID matchmakingmodel.UserID) {
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	_ = h.cancelMatchmakingUseCase.Execute(ctx, userID)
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
	case errors.Is(err, usecase.ErrBuddyInviteCodeRequired):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, usecase.ErrInvalidBuddyInviteCode):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, usecase.ErrSelfBuddyInviteCode):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, usecase.ErrExpiredBuddyInviteCode):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, usecase.ErrConsumedBuddyInviteCode):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, usecase.ErrInvalidUserLocation):
		return connect.NewError(connect.CodeInvalidArgument, err)
	case errors.Is(err, usecase.ErrBuddyLocationRequired):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, usecase.ErrBuddyLocationTooFar):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, buddymodel.ErrUserNotInBuddy):
		return connect.NewError(connect.CodeInternal, err)
	default:
		return connect.NewError(connect.CodeInternal, err)
	}
}

func recordMatchmakingError(span trace.Span, err error) error {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
	return err
}

func newMatchmakingBuddyResponse(buddy *buddymodel.Buddy, buddyUserID *buddymodel.UserID) *matchmakingv1.Buddy {
	res := &matchmakingv1.Buddy{}
	if buddy != nil {
		res.BuddyId = buddy.ID().Value()
	}
	if buddyUserID != nil {
		res.BuddyUserId = buddyUserID.Value()
	}
	return res
}

func newStartMatchmakingResponse(partyID *matchmakingmodel.PartyID) *matchmakingv1.StartMatchmakingResponse {
	if partyID == nil {
		return &matchmakingv1.StartMatchmakingResponse{}
	}
	return &matchmakingv1.StartMatchmakingResponse{
		PartyId: partyID.Value(),
	}
}

func (h *MatchmakingHandler) resolveLoginUserID(ctx context.Context, header http.Header) (matchmakingmodel.UserID, error) {
	loginUserID, err := h.authenticatedUserResolver.Resolve(ctx, header)
	if err != nil {
		return matchmakingmodel.UserID{}, connect.NewError(connect.CodeUnauthenticated, err)
	}
	return matchmakingmodel.NewUserID(loginUserID.Value()), nil
}
