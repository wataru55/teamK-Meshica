package service

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

var (
	ErrListPartyMessagesPartyRepositoryNotConfigured = errors.New("party repository is not configured")
	ErrListPartyMessagesQueryRepositoryNotConfigured = errors.New("list party messages query repository is not configured")
)

type ListPartyMessagesInput struct {
	UserID          interactionmodel.UserID
	PartyID         interactionmodel.PartyID
	Limit           int32
	BeforeMessageID *interactionmodel.MessageID
}

type ListPartyMessagesService interface {
	ListPartyMessages(ctx context.Context, input ListPartyMessagesInput) ([]*interactionmodel.Message, error)
}

type listPartyMessagesService struct {
	partyRepository interactionrepository.PartyRepository
	queryRepository interactionrepository.ListPartyMessagesQueryRepository
}

func NewListPartyMessagesService(
	partyRepository interactionrepository.PartyRepository,
	queryRepository interactionrepository.ListPartyMessagesQueryRepository,
) (ListPartyMessagesService, error) {
	if partyRepository == nil {
		return nil, ErrListPartyMessagesPartyRepositoryNotConfigured
	}
	if queryRepository == nil {
		return nil, ErrListPartyMessagesQueryRepositoryNotConfigured
	}

	return &listPartyMessagesService{
		partyRepository: partyRepository,
		queryRepository: queryRepository,
	}, nil
}

func (s *listPartyMessagesService) ListPartyMessages(
	ctx context.Context,
	input ListPartyMessagesInput,
) ([]*interactionmodel.Message, error) {
	hasUser, err := s.partyRepository.HasUser(ctx, input.PartyID, input.UserID)
	if err != nil {
		return nil, err
	}
	if !hasUser {
		return nil, interactionmodel.ErrUserNotInParty
	}

	if input.BeforeMessageID == nil {
		return s.queryRepository.ListLatestPartyMessages(ctx, input.PartyID, input.Limit)
	}

	return s.queryRepository.ListPartyMessagesBefore(
		ctx,
		input.PartyID,
		*input.BeforeMessageID,
		input.Limit,
	)
}
