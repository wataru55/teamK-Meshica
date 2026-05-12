package usecase

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var deleteMyBuddyTracer = otel.Tracer("backend/src/usecase/delete_my_buddy")

type DeleteMyBuddyUseCase interface {
	Execute(ctx context.Context, userID buddymodel.UserID) error
}

type deleteMyBuddyUseCase struct {
	buddyRepository       buddyrepository.BuddyRepository
	matchmakingRepository matchmakingrepository.MatchmakingRepository
}

func NewDeleteMyBuddyUseCase(
	buddyRepository buddyrepository.BuddyRepository,
	matchmakingRepository matchmakingrepository.MatchmakingRepository,
) DeleteMyBuddyUseCase {
	return &deleteMyBuddyUseCase{
		buddyRepository:       buddyRepository,
		matchmakingRepository: matchmakingRepository,
	}
}

func (u *deleteMyBuddyUseCase) Execute(ctx context.Context, userID buddymodel.UserID) error {
	ctx, span := deleteMyBuddyTracer.Start(ctx, "DeleteMyBuddyUseCase.Execute")
	defer span.End()
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	status, err := u.matchmakingRepository.GetMatchMakingStatusByUserID(ctx, matchmakingmodel.NewUserID(userID.Value()))
	if err != nil {
		recordDeleteMyBuddyUseCaseError(span, err)
		return err
	}
	span.SetAttributes(attribute.String("meshica.matchmaking_status", status.Value()))
	if status.Value() == matchmakingmodel.MatchMakingStatusWaiting {
		recordDeleteMyBuddyUseCaseError(span, ErrBuddyOperationNotAllowedWhileWaiting)
		return ErrBuddyOperationNotAllowedWhileWaiting
	}

	buddy, err := u.buddyRepository.FindByUserID(ctx, userID)
	if err != nil {
		recordDeleteMyBuddyUseCaseError(span, err)
		return err
	}
	if buddy == nil {
		span.SetAttributes(attribute.Bool("meshica.buddy_found", false))
		return nil
	}
	span.SetAttributes(
		attribute.Bool("meshica.buddy_found", true),
		attribute.String("meshica.buddy_id", buddy.ID().Value()),
	)

	if err := u.buddyRepository.Delete(ctx, buddy.ID()); err != nil {
		recordDeleteMyBuddyUseCaseError(span, err)
		return err
	}
	return nil
}

func recordDeleteMyBuddyUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
