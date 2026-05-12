package usecase

import (
	"context"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var cancelMatchmakingTracer = otel.Tracer("backend/src/usecase/cancel_matchmaking")

type CancelMatchmakingUseCase interface {
	Execute(ctx context.Context, userID matchmakingmodel.UserID) error
}

type cancelMatchmakingUseCase struct {
	repository matchmakingrepository.MatchmakingRepository
}

func NewCancelMatchmakingUseCase(repository matchmakingrepository.MatchmakingRepository) CancelMatchmakingUseCase {
	return &cancelMatchmakingUseCase{repository: repository}
}

func (u *cancelMatchmakingUseCase) Execute(ctx context.Context, userID matchmakingmodel.UserID) error {
	ctx, span := cancelMatchmakingTracer.Start(ctx, "CancelMatchmakingUseCase.Execute")
	defer span.End()
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	status, err := u.repository.GetMatchMakingStatusByUserID(ctx, userID)
	if err != nil {
		recordCancelMatchmakingUseCaseError(span, err)
		return err
	}
	span.SetAttributes(attribute.String("meshica.previous_matchmaking_status", status.Value()))
	if status.Value() != matchmakingmodel.MatchMakingStatusWaiting {
		span.SetAttributes(attribute.Bool("meshica.status_changed", false))
		return nil
	}

	noneStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusNone)
	if err != nil {
		recordCancelMatchmakingUseCaseError(span, err)
		return err
	}

	if err := u.repository.UpdateMatchMakingStatusByUserID(ctx, userID, noneStatus); err != nil {
		recordCancelMatchmakingUseCaseError(span, err)
		return err
	}
	span.SetAttributes(
		attribute.Bool("meshica.status_changed", true),
		attribute.String("meshica.matchmaking_status", noneStatus.Value()),
	)
	return nil
}

func recordCancelMatchmakingUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
