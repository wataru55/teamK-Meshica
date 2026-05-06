package usecase

import (
	"context"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var startMatchmakingV2Tracer = otel.Tracer("backend/src/usecase/start_matchmaking_v2")

type StartMatchmakingV2Repository interface {
	FindActivePartyByUserIDSince(ctx context.Context, userID matchmakingmodel.UserID, since time.Time) (*matchmakingmodel.PartyID, error)
	GetMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error)
	StartWaitingWithBuddyByUserID(ctx context.Context, userID matchmakingmodel.UserID) error
}

type StartMatchmakingV2UseCase interface {
	Execute(ctx context.Context, input StartMatchmakingV2Input) (*matchmakingmodel.PartyID, error)
	Watch(ctx context.Context, input StartMatchmakingV2Input) (StartMatchmakingWatchResult, error)
}

type StartMatchmakingV2Input struct {
	UserID      matchmakingmodel.UserID
	RequestedAt time.Time
	Latitude    float64
	Longitude   float64
}

type startMatchmakingV2UseCase struct {
	repository         StartMatchmakingV2Repository
	watchRepository    matchmakingrepository.StartMatchmakingV2WatchQueryRepository
	locationRepository buddyrepository.BuddyLocationRepository
}

func NewStartMatchmakingV2UseCase(
	repository StartMatchmakingV2Repository,
	watchRepository matchmakingrepository.StartMatchmakingV2WatchQueryRepository,
	locationRepository buddyrepository.BuddyLocationRepository,
) StartMatchmakingV2UseCase {
	return &startMatchmakingV2UseCase{
		repository:         repository,
		watchRepository:    watchRepository,
		locationRepository: locationRepository,
	}
}

func (u *startMatchmakingV2UseCase) Execute(ctx context.Context, input StartMatchmakingV2Input) (*matchmakingmodel.PartyID, error) {
	ctx, span := startMatchmakingV2Tracer.Start(ctx, "StartMatchmakingV2UseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.login_user_id", input.UserID.Value()),
		attribute.Bool("meshica.has_location", input.Latitude != 0 || input.Longitude != 0),
	)

	if err := validateLocation(input.Latitude, input.Longitude); err != nil {
		recordStartMatchmakingV2UseCaseError(span, err)
		return nil, err
	}

	partyID, err := u.repository.FindActivePartyByUserIDSince(ctx, input.UserID, input.RequestedAt)
	if err != nil {
		recordStartMatchmakingV2UseCaseError(span, err)
		return nil, err
	}
	if partyID != nil {
		span.SetAttributes(
			attribute.Bool("meshica.has_active_party", true),
			attribute.String("meshica.party_id", partyID.Value()),
		)
		return partyID, nil
	}
	span.SetAttributes(attribute.Bool("meshica.has_active_party", false))

	if err := u.updateLocationIfNeeded(ctx, input); err != nil {
		recordStartMatchmakingV2UseCaseError(span, err)
		return nil, err
	}

	if err := u.repository.StartWaitingWithBuddyByUserID(ctx, input.UserID); err != nil {
		recordStartMatchmakingV2UseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.String("meshica.matchmaking_status", matchmakingmodel.MatchMakingStatusWaiting))

	return nil, nil
}

func (u *startMatchmakingV2UseCase) updateLocationIfNeeded(ctx context.Context, input StartMatchmakingV2Input) error {
	ctx, span := startMatchmakingV2Tracer.Start(ctx, "StartMatchmakingV2UseCase.updateLocationIfNeeded")
	defer span.End()
	span.SetAttributes(attribute.String("meshica.login_user_id", input.UserID.Value()))

	userID := buddymodel.NewUserID(input.UserID.Value())
	hasBuddyAndLocation, err := u.locationRepository.HasBuddyAndLocation(ctx, userID)
	if err != nil {
		recordStartMatchmakingV2UseCaseError(span, err)
		return err
	}
	span.SetAttributes(attribute.Bool("meshica.has_buddy_and_location", hasBuddyAndLocation))
	if hasBuddyAndLocation {
		return nil
	}
	if err := u.locationRepository.UpdateUserLocation(ctx, userID, input.Latitude, input.Longitude); err != nil {
		recordStartMatchmakingV2UseCaseError(span, err)
		return err
	}
	span.SetAttributes(attribute.Bool("meshica.location_updated", true))
	return nil
}

func (u *startMatchmakingV2UseCase) Watch(ctx context.Context, input StartMatchmakingV2Input) (StartMatchmakingWatchResult, error) {
	ctx, span := startMatchmakingV2Tracer.Start(ctx, "StartMatchmakingV2UseCase.Watch")
	defer span.End()
	span.SetAttributes(attribute.String("meshica.login_user_id", input.UserID.Value()))

	snapshot, err := u.watchRepository.GetStartMatchmakingV2WatchSnapshot(ctx, input.UserID, input.RequestedAt)
	if err != nil {
		recordStartMatchmakingV2UseCaseError(span, err)
		return StartMatchmakingWatchResult{}, err
	}
	span.SetAttributes(attribute.String("meshica.matchmaking_status", snapshot.MatchMakingStatus.Value()))
	if snapshot.PartyID != nil {
		span.SetAttributes(
			attribute.String("meshica.party_id", snapshot.PartyID.Value()),
			attribute.String("meshica.watch_result", "matched"),
		)
		return StartMatchmakingWatchResult{PartyID: snapshot.PartyID}, nil
	}

	if snapshot.MatchMakingStatus.Value() != matchmakingmodel.MatchMakingStatusWaiting {
		span.SetAttributes(attribute.String("meshica.watch_result", "canceled"))
		return StartMatchmakingWatchResult{Canceled: true}, nil
	}

	span.SetAttributes(attribute.String("meshica.watch_result", "waiting"))
	return StartMatchmakingWatchResult{}, nil
}

func recordStartMatchmakingV2UseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
