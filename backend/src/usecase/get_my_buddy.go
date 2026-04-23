package usecase

import (
	"context"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
)

type GetMyBuddyOutput struct {
	HasBuddy    bool
	Buddy       *buddymodel.Buddy
	BuddyUserID *buddymodel.UserID
}

type GetMyBuddyUseCase interface {
	Execute(ctx context.Context, userID buddymodel.UserID) (*GetMyBuddyOutput, error)
}

type getMyBuddyUseCase struct {
	buddyRepository buddyrepository.BuddyRepository
}

func NewGetMyBuddyUseCase(buddyRepository buddyrepository.BuddyRepository) GetMyBuddyUseCase {
	return &getMyBuddyUseCase{
		buddyRepository: buddyRepository,
	}
}

func (u *getMyBuddyUseCase) Execute(ctx context.Context, userID buddymodel.UserID) (*GetMyBuddyOutput, error) {
	buddy, err := u.buddyRepository.FindByUserID(ctx, userID)
	if err != nil {
		return nil, err
	}
	if buddy == nil {
		return &GetMyBuddyOutput{HasBuddy: false}, nil
	}

	buddyUserID, err := buddy.BuddyUserIDOf(userID)
	if err != nil {
		return nil, err
	}

	return &GetMyBuddyOutput{
		HasBuddy:    true,
		Buddy:       buddy,
		BuddyUserID: &buddyUserID,
	}, nil
}
