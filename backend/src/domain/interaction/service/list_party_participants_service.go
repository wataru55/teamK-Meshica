package service

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

var (
	ErrListPartyParticipantsPartyRepositoryNotConfigured = errors.New("party repository is not configured")
	ErrListPartyParticipantsQueryRepositoryNotConfigured = errors.New("list party participants query repository is not configured")
)

type ListPartyParticipantsInput struct {
	UserID  interactionmodel.UserID
	PartyID interactionmodel.PartyID
}

type ListPartyParticipantsService interface {
	ListPartyParticipants(ctx context.Context, input ListPartyParticipantsInput) ([]interactionmodel.User, error)
}

type listPartyParticipantsService struct {
	partyRepository interactionrepository.PartyRepository
	queryRepository interactionrepository.ListPartyParticipantsQueryRepository
}

func NewListPartyParticipantsService(
	partyRepository interactionrepository.PartyRepository,
	queryRepository interactionrepository.ListPartyParticipantsQueryRepository,
) (ListPartyParticipantsService, error) {
	if partyRepository == nil {
		return nil, ErrListPartyParticipantsPartyRepositoryNotConfigured
	}
	if queryRepository == nil {
		return nil, ErrListPartyParticipantsQueryRepositoryNotConfigured
	}

	return &listPartyParticipantsService{
		partyRepository: partyRepository,
		queryRepository: queryRepository,
	}, nil
}

func (s *listPartyParticipantsService) ListPartyParticipants(
	ctx context.Context,
	input ListPartyParticipantsInput,
) ([]interactionmodel.User, error) {
	hasUser, err := s.partyRepository.HasUser(ctx, input.PartyID, input.UserID)
	if err != nil {
		return nil, err
	}
	if !hasUser {
		return nil, interactionmodel.ErrUserNotInParty
	}

	return s.queryRepository.ListPartyParticipants(ctx, input.PartyID)
}
