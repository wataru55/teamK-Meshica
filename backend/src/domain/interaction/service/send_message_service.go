package service

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

var (
	ErrPartyRepositoryNotConfigured = errors.New("party repository is not configured")
)

type CreateMessageInput struct {
	PartyID         interactionmodel.PartyID
	SenderID        interactionmodel.UserID
	Content         *interactionmodel.MessageContent
	MessageID       interactionmodel.MessageID
	CreatedAtUnixMs int64
	UpdatedAtUnixMs int64
}

type SendMessageService interface {
	CreateMessage(ctx context.Context, input CreateMessageInput) (*interactionmodel.Message, error)
}

type sendMessageService struct {
	partyRepository interactionrepository.PartyRepository
}

func NewSendMessageService(
	partyRepository interactionrepository.PartyRepository,
) (SendMessageService, error) {
	if partyRepository == nil {
		return nil, ErrPartyRepositoryNotConfigured
	}

	return &sendMessageService{
		partyRepository: partyRepository,
	}, nil
}

func (s *sendMessageService) CreateMessage(ctx context.Context, input CreateMessageInput) (*interactionmodel.Message, error) {
	hasUser, err := s.partyRepository.HasUser(ctx, input.PartyID, input.SenderID)
	if err != nil {
		return nil, err
	}
	if !hasUser {
		return nil, interactionmodel.ErrUserNotInParty
	}

	return interactionmodel.NewMessage(
		input.MessageID,
		input.PartyID,
		input.SenderID,
		input.Content,
		input.CreatedAtUnixMs,
		input.UpdatedAtUnixMs,
	), nil
}
