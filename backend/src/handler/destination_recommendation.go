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
	logger := slog.With(
		"component", "destination_recommendation_handler",
		"party_id", req.Msg.GetPartyId(),
	)
	logger.Info("request destination recommendation rpc received")

	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		logger.Error("failed to resolve login user id", "err", err)
		return err
	}
	logger = logger.With("requester_id", userID.Value())
	logger.Info("login user resolved")
	if strings.TrimSpace(req.Msg.GetPartyId()) == "" {
		logger.Warn("party_id is missing")
		return connect.NewError(connect.CodeInvalidArgument, errors.New("party_id is required"))
	}

	err = h.requestDestinationRecommendationUseCase.Execute(
		ctx,
		usecase.RequestDestinationRecommendationInput{
			PartyID:     interactionmodel.NewPartyID(req.Msg.GetPartyId()),
			RequesterID: userID,
		},
		func(status usecase.RequestDestinationRecommendationStatus) error {
			logger.Info("sending destination recommendation stream status", "status", status)
			if err := stream.Send(&interactionv1.RequestDestinationRecommendationResponse{
				Status: newRequestDestinationRecommendationStatus(status),
			}); err != nil {
				logger.Error("failed to send destination recommendation stream status", "status", status, "err", err)
				return err
			}
			logger.Info("destination recommendation stream status sent", "status", status)
			return nil
		},
	)
	if err != nil {
		logger.Error("request destination recommendation usecase failed", "err", err)
		if errors.Is(err, interactionmodel.ErrUserNotInParty) {
			return connect.NewError(connect.CodePermissionDenied, err)
		}
		if errors.Is(err, usecase.ErrRequestDestinationRecommendationPartyNotFound) {
			return connect.NewError(connect.CodeNotFound, err)
		}
		return connect.NewError(connect.CodeInternal, err)
	}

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
