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
)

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
	slog.Info(
		"request topic recommendation rpc received",
		"component", "topic_recommendation_handler",
		"party_id", req.Msg.GetPartyId(),
	)

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return err
	}
	if strings.TrimSpace(req.Msg.GetPartyId()) == "" {
		return connect.NewError(connect.CodeInvalidArgument, errors.New("party_id is required"))
	}

	err = h.requestTopicRecommendationUseCase.Execute(
		ctx,
		usecase.RequestTopicRecommendationInput{
			PartyID:     interactionmodel.NewPartyID(req.Msg.GetPartyId()),
			RequesterID: userID,
		},
		func(status usecase.RequestTopicRecommendationStatus) error {
			return stream.Send(&interactionv1.RequestTopicRecommendationResponse{
				Status: newRequestTopicRecommendationStatus(status),
			})
		},
	)
	if err != nil {
		if errors.Is(err, interactionmodel.ErrUserNotInParty) {
			return connect.NewError(connect.CodePermissionDenied, err)
		}
		if errors.Is(err, usecase.ErrRequestTopicRecommendationPartyNotFound) {
			return connect.NewError(connect.CodeNotFound, err)
		}
		return connect.NewError(connect.CodeInternal, err)
	}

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
