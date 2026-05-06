package usecase

import (
	"context"

	matchmakingv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var getMyMatchmakingStatusSnapshotTracer = otel.Tracer("backend/src/usecase/get_my_matchmaking_status_snapshot")

type GetMyMatchmakingStatusSnapshotUseCase interface {
	Execute(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingv1.SubscribeMyMatchmakingStatusResponse, error)
}

type getMyMatchmakingStatusSnapshotUseCase struct {
	repository matchmakingrepository.MyMatchmakingStatusSnapshotRepository
}

func NewGetMyMatchmakingStatusSnapshotUseCase(
	repository matchmakingrepository.MyMatchmakingStatusSnapshotRepository,
) GetMyMatchmakingStatusSnapshotUseCase {
	return &getMyMatchmakingStatusSnapshotUseCase{repository: repository}
}

func (u *getMyMatchmakingStatusSnapshotUseCase) Execute(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingv1.SubscribeMyMatchmakingStatusResponse, error) {
	ctx, span := getMyMatchmakingStatusSnapshotTracer.Start(ctx, "GetMyMatchmakingStatusSnapshotUseCase.Execute")
	defer span.End()
	span.SetAttributes(attribute.String("meshica.login_user_id", userID.Value()))

	snapshot, err := u.repository.GetMyMatchmakingStatusSnapshot(ctx, userID)
	if err != nil {
		recordGetMyMatchmakingStatusSnapshotUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(
		attribute.String("meshica.matchmaking_status", snapshot.MatchMakingStatus.Value()),
		attribute.Bool("meshica.buddy_failed", snapshot.BuddyFailed),
		attribute.Bool("meshica.has_buddy", snapshot.BuddyID != nil && snapshot.BuddyUserID != nil),
	)

	res := &matchmakingv1.SubscribeMyMatchmakingStatusResponse{
		Status:      toPublicMatchmakingStatus(snapshot.MatchMakingStatus),
		BuddyStatus: matchmakingv1.BuddyStatus_BUDDY_STATUS_NONE,
	}
	if snapshot.BuddyFailed {
		res.BuddyStatus = matchmakingv1.BuddyStatus_BUDDY_STATUS_FAILED
		return res, nil
	}
	if snapshot.BuddyID != nil && snapshot.BuddyUserID != nil {
		res.BuddyStatus = matchmakingv1.BuddyStatus_BUDDY_STATUS_SUCCESS
		res.Buddy = &matchmakingv1.Buddy{
			BuddyId:     snapshot.BuddyID.Value(),
			BuddyUserId: snapshot.BuddyUserID.Value(),
		}
	}

	return res, nil
}

func recordGetMyMatchmakingStatusSnapshotUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func toPublicMatchmakingStatus(status matchmakingmodel.MatchMakingStatus) matchmakingv1.MatchmakingStatus {
	switch status.Value() {
	case matchmakingmodel.MatchMakingStatusNone, matchmakingmodel.MatchMakingStatusMatched:
		return matchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_NONE
	case matchmakingmodel.MatchMakingStatusWaiting:
		return matchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_WAITING
	default:
		return matchmakingv1.MatchmakingStatus_MATCHMAKING_STATUS_UNSPECIFIED
	}
}
