package service

import (
	"context"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

type PartyUserMembershipService struct {
	partyRepository interactionrepository.PartyRepository
}

func NewPartyUserMembershipService(
	partyRepository interactionrepository.PartyRepository,
) *PartyUserMembershipService {
	return &PartyUserMembershipService{
		partyRepository: partyRepository,
	}
}

func (s *PartyUserMembershipService) EnsureUserBelongsToParty(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	userID interactionmodel.UserID,
) error {
	ok, err := s.partyRepository.HasUser(ctx, partyID, userID)
	if err != nil {
		return err
	}
	if !ok {
		return interactionmodel.ErrUserNotInParty
	}

	return nil
}
