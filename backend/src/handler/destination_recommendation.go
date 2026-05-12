package handler

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"strings"

	"connectrpc.com/connect"
	interactionv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/interaction/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/interaction/v1/interactionv1connect"
	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var destinationRecommendationHandlerTracer = otel.Tracer("backend/src/handler/destination_recommendation")

type DestinationRecommendationHandler struct {
	interactionv1connect.UnimplementedDestinationRecommendationServiceHandler
	requestDestinationRecommendationUseCase usecase.RequestDestinationRecommendationUseCase
	authenticatedUserResolver               authhandler.AuthenticatedUserResolver
}

func NewDestinationRecommendationHandler(
	requestDestinationRecommendationUseCase usecase.RequestDestinationRecommendationUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
) *DestinationRecommendationHandler {
	return &DestinationRecommendationHandler{
		requestDestinationRecommendationUseCase: requestDestinationRecommendationUseCase,
		authenticatedUserResolver:               authenticatedUserResolver,
	}
}

func (h *DestinationRecommendationHandler) RequestDestinationRecommendation(
	ctx context.Context,
	req *connect.Request[interactionv1.RequestDestinationRecommendationRequest],
	stream *connect.ServerStream[interactionv1.RequestDestinationRecommendationResponse],
) error {
	ctx, span := destinationRecommendationHandlerTracer.Start(ctx, "DestinationRecommendationHandler.RequestDestinationRecommendation")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.interaction.v1.DestinationRecommendationService"),
		attribute.String("rpc.method", "RequestDestinationRecommendation"),
		attribute.String("meshica.party_id", req.Msg.GetPartyId()),
	)

	logger := slog.With(
		"component", "destination_recommendation_handler",
		"party_id", req.Msg.GetPartyId(),
	)
	logger.Info("request destination recommendation rpc received")

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		logger.Error("failed to resolve login user id", "err", err)
		return recordDestinationRecommendationError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))
	logger = logger.With("requester_id", userID.Value())
	logger.Info("login user resolved")
	if strings.TrimSpace(req.Msg.GetPartyId()) == "" {
		logger.Warn("party_id is missing")
		return recordConnectError(span, connect.CodeInvalidArgument, errors.New("party_id is required"))
	}

	statusCount := 0
	err = h.requestDestinationRecommendationUseCase.Execute(
		ctx,
		usecase.RequestDestinationRecommendationInput{
			PartyID:     interactionmodel.NewPartyID(req.Msg.GetPartyId()),
			RequesterID: userID,
		},
		func(status usecase.RequestDestinationRecommendationStatus) error {
			statusCount++
			span.SetAttributes(
				attribute.String("meshica.last_status", string(status)),
				attribute.Int("meshica.status_count", statusCount),
			)
			span.AddEvent(
				"destination_recommendation.status_sent",
				trace.WithAttributes(attribute.String("meshica.status", string(status))),
			)
			logger.Info("sending destination recommendation stream status", "status", status)
			if err := stream.Send(&interactionv1.RequestDestinationRecommendationResponse{
				Status: newRequestDestinationRecommendationStatus(status),
			}); err != nil {
				logger.Error("failed to send destination recommendation stream status", "status", status, "err", err)
				span.SetAttributes(attribute.String("meshica.stream_outcome", "send_error"))
				span.RecordError(err)
				return err
			}
			logger.Info("destination recommendation stream status sent", "status", status)
			return nil
		},
	)
	if err != nil {
		logger.Error("request destination recommendation usecase failed", "err", err)
		if errors.Is(err, interactionmodel.ErrUserNotInParty) {
			return recordConnectError(span, connect.CodePermissionDenied, err)
		}
		if errors.Is(err, usecase.ErrRequestDestinationRecommendationPartyNotFound) {
			return recordConnectError(span, connect.CodeNotFound, err)
		}
		return recordConnectError(span, connect.CodeInternal, err)
	}

	span.SetAttributes(attribute.String("meshica.stream_outcome", "completed"))
	logger.Info("request destination recommendation rpc completed")
	return nil
}

func (h *DestinationRecommendationHandler) resolveLoginUserID(
	ctx context.Context,
	header http.Header,
) (interactionmodel.UserID, error) {
	loginUserID, err := h.authenticatedUserResolver.Resolve(ctx, header)
	if err != nil {
		return interactionmodel.UserID{}, connect.NewError(connect.CodeUnauthenticated, err)
	}
	return interactionmodel.NewUserID(loginUserID.Value()), nil
}

func newRequestDestinationRecommendationStatus(
	status usecase.RequestDestinationRecommendationStatus,
) interactionv1.RequestDestinationRecommendationStatus {
	switch status {
	case usecase.RequestDestinationRecommendationStatusInProgress:
		return interactionv1.RequestDestinationRecommendationStatus_REQUEST_DESTINATION_RECOMMENDATION_STATUS_IN_PROGRESS
	case usecase.RequestDestinationRecommendationStatusSucceeded:
		return interactionv1.RequestDestinationRecommendationStatus_REQUEST_DESTINATION_RECOMMENDATION_STATUS_SUCCEEDED
	case usecase.RequestDestinationRecommendationStatusFailed:
		return interactionv1.RequestDestinationRecommendationStatus_REQUEST_DESTINATION_RECOMMENDATION_STATUS_FAILED
	case usecase.RequestDestinationRecommendationStatusRateLimited:
		return interactionv1.RequestDestinationRecommendationStatus_REQUEST_DESTINATION_RECOMMENDATION_STATUS_RATE_LIMITED
	case usecase.RequestDestinationRecommendationStatusNoDestinationFound:
		return interactionv1.RequestDestinationRecommendationStatus_REQUEST_DESTINATION_RECOMMENDATION_STATUS_NO_DESTINATION_FOUND
	default:
		return interactionv1.RequestDestinationRecommendationStatus_REQUEST_DESTINATION_RECOMMENDATION_STATUS_UNSPECIFIED
	}
}

func recordDestinationRecommendationError(span trace.Span, err error) error {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
	return err
}
