package usecase

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

var ErrListPartyParticipantsPartyRepositoryNotConfigured = errors.New("party repository is not configured")

type ListPartyParticipantsInput struct {
	UserID  interactionmodel.UserID
	PartyID interactionmodel.PartyID
}

type ListPartyParticipantsUseCase interface {
	Execute(ctx context.Context, input ListPartyParticipantsInput) ([]interactionmodel.User, error)
}

type listPartyParticipantsUseCase struct {
	partyRepository interactionrepository.PartyRepository
}

func NewListPartyParticipantsUseCase(
	partyRepository interactionrepository.PartyRepository,
) (ListPartyParticipantsUseCase, error) {
	if partyRepository == nil {
		return nil, ErrListPartyParticipantsPartyRepositoryNotConfigured
	}

	return &listPartyParticipantsUseCase{
		partyRepository: partyRepository,
	}, nil
}

func (u *listPartyParticipantsUseCase) Execute(
	ctx context.Context,
	input ListPartyParticipantsInput,
) ([]interactionmodel.User, error) {
	party, err := u.partyRepository.FindByID(ctx, input.PartyID)
	if err != nil {
		return nil, err
	}

	return party.ListParticipants(input.UserID)
}
