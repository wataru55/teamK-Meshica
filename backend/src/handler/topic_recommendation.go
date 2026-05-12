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

var topicRecommendationHandlerTracer = otel.Tracer("backend/src/handler/topic_recommendation")

type TopicRecommendationHandler struct {
	interactionv1connect.UnimplementedTopicRecommendationServiceHandler
	requestTopicRecommendationUseCase usecase.RequestTopicRecommendationUseCase
	authenticatedUserResolver         authhandler.AuthenticatedUserResolver
}

func NewTopicRecommendationHandler(
	requestTopicRecommendationUseCase usecase.RequestTopicRecommendationUseCase,
	authenticatedUserResolver authhandler.AuthenticatedUserResolver,
) *TopicRecommendationHandler {
	return &TopicRecommendationHandler{
		requestTopicRecommendationUseCase: requestTopicRecommendationUseCase,
		authenticatedUserResolver:         authenticatedUserResolver,
	}
}

func (h *TopicRecommendationHandler) RequestTopicRecommendation(
	ctx context.Context,
	req *connect.Request[interactionv1.RequestTopicRecommendationRequest],
	stream *connect.ServerStream[interactionv1.RequestTopicRecommendationResponse],
) error {
	ctx, span := topicRecommendationHandlerTracer.Start(ctx, "TopicRecommendationHandler.RequestTopicRecommendation")
	defer span.End()
	span.SetAttributes(
		attribute.String("rpc.system", "connect"),
		attribute.String("rpc.service", "public.interaction.v1.TopicRecommendationService"),
		attribute.String("rpc.method", "RequestTopicRecommendation"),
		attribute.String("meshica.party_id", req.Msg.GetPartyId()),
	)

	slog.Info(
		"request topic recommendation rpc received",
		"component", "topic_recommendation_handler",
		"party_id", req.Msg.GetPartyId(),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return recordTopicRecommendationError(span, err)
	}
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))
	if strings.TrimSpace(req.Msg.GetPartyId()) == "" {
		return recordConnectError(span, connect.CodeInvalidArgument, errors.New("party_id is required"))
	}

	statusCount := 0
	err = h.requestTopicRecommendationUseCase.Execute(
		ctx,
		usecase.RequestTopicRecommendationInput{
			PartyID:     interactionmodel.NewPartyID(req.Msg.GetPartyId()),
			RequesterID: userID,
		},
		func(status usecase.RequestTopicRecommendationStatus) error {
			statusCount++
			span.SetAttributes(
				attribute.String("meshica.last_status", string(status)),
				attribute.Int("meshica.status_count", statusCount),
			)
			span.AddEvent(
				"topic_recommendation.status_sent",
				trace.WithAttributes(attribute.String("meshica.status", string(status))),
			)
			if err := stream.Send(&interactionv1.RequestTopicRecommendationResponse{
				Status: newRequestTopicRecommendationStatus(status),
			}); err != nil {
				span.SetAttributes(attribute.String("meshica.stream_outcome", "send_error"))
				span.RecordError(err)
				return err
			}
			return nil
		},
	)
	if err != nil {
		if errors.Is(err, interactionmodel.ErrUserNotInParty) {
			return recordConnectError(span, connect.CodePermissionDenied, err)
		}
		if errors.Is(err, usecase.ErrRequestTopicRecommendationPartyNotFound) {
			return recordConnectError(span, connect.CodeNotFound, err)
		}
		return recordConnectError(span, connect.CodeInternal, err)
	}

	span.SetAttributes(attribute.String("meshica.stream_outcome", "completed"))
	return nil
}

func (h *TopicRecommendationHandler) resolveLoginUserID(
	ctx context.Context,
	header http.Header,
) (interactionmodel.UserID, error) {
	loginUserID, err := h.authenticatedUserResolver.Resolve(ctx, header)
	if err != nil {
		return interactionmodel.UserID{}, connect.NewError(connect.CodeUnauthenticated, err)
	}
	return interactionmodel.NewUserID(loginUserID.Value()), nil
}

func newRequestTopicRecommendationStatus(
	status usecase.RequestTopicRecommendationStatus,
) interactionv1.RequestTopicRecommendationStatus {
	switch status {
	case usecase.RequestTopicRecommendationStatusInProgress:
		return interactionv1.RequestTopicRecommendationStatus_REQUEST_TOPIC_RECOMMENDATION_STATUS_IN_PROGRESS
	case usecase.RequestTopicRecommendationStatusSucceeded:
		return interactionv1.RequestTopicRecommendationStatus_REQUEST_TOPIC_RECOMMENDATION_STATUS_SUCCEEDED
	case usecase.RequestTopicRecommendationStatusFailed:
		return interactionv1.RequestTopicRecommendationStatus_REQUEST_TOPIC_RECOMMENDATION_STATUS_FAILED
	case usecase.RequestTopicRecommendationStatusRateLimited:
		return interactionv1.RequestTopicRecommendationStatus_REQUEST_TOPIC_RECOMMENDATION_STATUS_RATE_LIMITED
	default:
		return interactionv1.RequestTopicRecommendationStatus_REQUEST_TOPIC_RECOMMENDATION_STATUS_UNSPECIFIED
	}
}

func recordTopicRecommendationError(span trace.Span, err error) error {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
	return err
}
