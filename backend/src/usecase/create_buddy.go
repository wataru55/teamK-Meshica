package usecase

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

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
	buddyUserID, err := communitymodel.NewUserID(input.BuddyUserID.Value())
	if err != nil {
		return nil, err
	}

	buddyUser, err := u.userRepository.FindByID(ctx, buddyUserID)
	if err != nil {
		return nil, err
	}
	if buddyUser == nil {
		return nil, communitymodel.ErrUserNotFound
	}

	myStatus, err := u.matchmakingRepository.GetMatchMakingStatusByUserID(ctx, matchmakingmodel.NewUserID(input.MyUserID.Value()))
	if err != nil {
		return nil, err
	}
	if myStatus.Value() == matchmakingmodel.MatchMakingStatusWaiting {
		return nil, ErrBuddyOperationNotAllowedWhileWaiting
	}

	buddyUserStatus, err := u.matchmakingRepository.GetMatchMakingStatusByUserID(ctx, matchmakingmodel.NewUserID(input.BuddyUserID.Value()))
	if err != nil {
		return nil, err
	}
	if buddyUserStatus.Value() == matchmakingmodel.MatchMakingStatusWaiting {
		return nil, ErrBuddyOperationNotAllowedWhileWaiting
	}

	existingBuddy, err := u.buddyRepository.FindByUserID(ctx, input.MyUserID)
	if err != nil {
		return nil, err
	}
	if existingBuddy != nil {
		return nil, ErrBuddyAlreadyExists
	}

	existingBuddy, err = u.buddyRepository.FindByUserID(ctx, input.BuddyUserID)
	if err != nil {
		return nil, err
	}
	if existingBuddy != nil {
		return nil, ErrBuddyAlreadyExists
	}

	buddy, err := buddymodel.NewBuddy(input.BuddyID, []buddymodel.UserID{input.MyUserID, input.BuddyUserID})
	if err != nil {
		return nil, err
	}

	if err := u.buddyRepository.Create(ctx, buddy); err != nil {
		return nil, err
	}

	return buddy, nil
}
