package usecase

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var createBuddyTracer = otel.Tracer("backend/src/usecase/create_buddy")

type CreateBuddyInput struct {
	BuddyID     buddymodel.BuddyID
	MyUserID    buddymodel.UserID
	BuddyUserID buddymodel.UserID
}

type CreateBuddyUseCase interface {
	Execute(ctx context.Context, input CreateBuddyInput) (*buddymodel.Buddy, error)
}

type createBuddyUseCase struct {
	buddyRepository       buddyrepository.BuddyRepository
	userRepository        communityrepository.UserRepository
	matchmakingRepository matchmakingrepository.MatchmakingRepository
}

func NewCreateBuddyUseCase(
	buddyRepository buddyrepository.BuddyRepository,
	userRepository communityrepository.UserRepository,
	matchmakingRepository matchmakingrepository.MatchmakingRepository,
) CreateBuddyUseCase {
	return &createBuddyUseCase{
		buddyRepository:       buddyRepository,
		userRepository:        userRepository,
		matchmakingRepository: matchmakingRepository,
	}
}

func (u *createBuddyUseCase) Execute(ctx context.Context, input CreateBuddyInput) (*buddymodel.Buddy, error) {
	ctx, span := createBuddyTracer.Start(ctx, "CreateBuddyUseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.buddy_id", input.BuddyID.Value()),
		attribute.String("meshica.login_user_id", input.MyUserID.Value()),
		attribute.String("meshica.buddy_user_id", input.BuddyUserID.Value()),
	)

	buddyUserID, err := communitymodel.NewUserID(input.BuddyUserID.Value())
	if err != nil {
		recordCreateBuddyUseCaseError(span, err)
		return nil, err
	}

	buddyUser, err := u.userRepository.FindByID(ctx, buddyUserID)
	if err != nil {
		recordCreateBuddyUseCaseError(span, err)
		return nil, err
	}
	if buddyUser == nil {
		recordCreateBuddyUseCaseError(span, communitymodel.ErrUserNotFound)
		return nil, communitymodel.ErrUserNotFound
	}

	myStatus, err := u.matchmakingRepository.GetMatchMakingStatusByUserID(ctx, matchmakingmodel.NewUserID(input.MyUserID.Value()))
	if err != nil {
		recordCreateBuddyUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.String("meshica.my_matchmaking_status", myStatus.Value()))
	if myStatus.Value() == matchmakingmodel.MatchMakingStatusWaiting {
		recordCreateBuddyUseCaseError(span, ErrBuddyOperationNotAllowedWhileWaiting)
		return nil, ErrBuddyOperationNotAllowedWhileWaiting
	}

	buddyUserStatus, err := u.matchmakingRepository.GetMatchMakingStatusByUserID(ctx, matchmakingmodel.NewUserID(input.BuddyUserID.Value()))
	if err != nil {
		recordCreateBuddyUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.String("meshica.buddy_user_matchmaking_status", buddyUserStatus.Value()))
	if buddyUserStatus.Value() == matchmakingmodel.MatchMakingStatusWaiting {
		recordCreateBuddyUseCaseError(span, ErrBuddyOperationNotAllowedWhileWaiting)
		return nil, ErrBuddyOperationNotAllowedWhileWaiting
	}

	existingBuddy, err := u.buddyRepository.FindByUserID(ctx, input.MyUserID)
	if err != nil {
		recordCreateBuddyUseCaseError(span, err)
		return nil, err
	}
	if existingBuddy != nil {
		recordCreateBuddyUseCaseError(span, ErrBuddyAlreadyExists)
		return nil, ErrBuddyAlreadyExists
	}

	existingBuddy, err = u.buddyRepository.FindByUserID(ctx, input.BuddyUserID)
	if err != nil {
		recordCreateBuddyUseCaseError(span, err)
		return nil, err
	}
	if existingBuddy != nil {
		recordCreateBuddyUseCaseError(span, ErrBuddyAlreadyExists)
		return nil, ErrBuddyAlreadyExists
	}

	buddy, err := buddymodel.NewBuddy(input.BuddyID, []buddymodel.UserID{input.MyUserID, input.BuddyUserID})
	if err != nil {
		recordCreateBuddyUseCaseError(span, err)
		return nil, err
	}

	if err := u.buddyRepository.Create(ctx, buddy); err != nil {
		recordCreateBuddyUseCaseError(span, err)
		return nil, err
	}

	return buddy, nil
}

func recordCreateBuddyUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
