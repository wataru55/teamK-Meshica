package handler

import (
	"context"
	"errors"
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
	userID, err := h.resolveLoginUserID(ctx, req.Header())
	if err != nil {
		return err
	}
	if strings.TrimSpace(req.Msg.GetPartyId()) == "" {
		return connect.NewError(connect.CodeInvalidArgument, errors.New("party_id is required"))
	}

	err = h.requestDestinationRecommendationUseCase.Execute(
		ctx,
		usecase.RequestDestinationRecommendationInput{
			PartyID:     interactionmodel.NewPartyID(req.Msg.GetPartyId()),
			RequesterID: userID,
		},
		func(status usecase.RequestDestinationRecommendationStatus) error {
			return stream.Send(&interactionv1.RequestDestinationRecommendationResponse{
				Status: newRequestDestinationRecommendationStatus(status),
			})
		},
	)
	if err != nil {
		if errors.Is(err, interactionmodel.ErrUserNotInParty) {
			return connect.NewError(connect.CodePermissionDenied, err)
		}
		if errors.Is(err, usecase.ErrRequestDestinationRecommendationPartyNotFound) {
			return connect.NewError(connect.CodeNotFound, err)
		}
		return connect.NewError(connect.CodeInternal, err)
	}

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
