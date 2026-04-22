package usecase

import (
	"context"
	"errors"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
)

var (
	ErrSendPartyMessageServiceNotConfigured     = errors.New("send message service is not configured")
	ErrSendPartyMessageRepositoryNotConfigured  = errors.New("message repository is not configured")
	ErrSendPartyMessageIDGeneratorNotConfigured = errors.New("message id generator is not configured")
)

type SendPartyMessageInput struct {
	PartyID  interactionmodel.PartyID
	SenderID interactionmodel.UserID
	Content  *interactionmodel.MessageContent
}

type MessageIDGenerator interface {
	NewMessageID() (interactionmodel.MessageID, error)
}

type SendPartyMessageUseCase interface {
	Execute(ctx context.Context, input SendPartyMessageInput) (*interactionmodel.Message, error)
}

type sendPartyMessageUseCase struct {
	sendMessageService interactionservice.SendMessageService
	messageRepository  interactionrepository.MessageRepository
	messageIDGenerator MessageIDGenerator
}

func NewSendPartyMessageUseCase(
	sendMessageService interactionservice.SendMessageService,
	messageRepository interactionrepository.MessageRepository,
	messageIDGenerator MessageIDGenerator,
) (SendPartyMessageUseCase, error) {
	if sendMessageService == nil {
		return nil, ErrSendPartyMessageServiceNotConfigured
	}
	if messageRepository == nil {
		return nil, ErrSendPartyMessageRepositoryNotConfigured
	}
	if messageIDGenerator == nil {
		return nil, ErrSendPartyMessageIDGeneratorNotConfigured
	}

	return &sendPartyMessageUseCase{
		sendMessageService: sendMessageService,
		messageRepository:  messageRepository,
		messageIDGenerator: messageIDGenerator,
	}, nil
}

func (u *sendPartyMessageUseCase) Execute(ctx context.Context, input SendPartyMessageInput) (*interactionmodel.Message, error) {
	messageID, err := u.messageIDGenerator.NewMessageID()
	if err != nil {
		return nil, err
	}

	nowUnixMilli := time.Now().UnixMilli()
	message, err := u.sendMessageService.CreateMessage(ctx, interactionservice.CreateMessageInput{
		PartyID:         input.PartyID,
		SenderID:        input.SenderID,
		Content:         input.Content,
		MessageID:       messageID,
		CreatedAtUnixMs: nowUnixMilli,
		UpdatedAtUnixMs: nowUnixMilli,
	})
	if err != nil {
		return nil, err
	}

	if err := u.messageRepository.Create(ctx, message); err != nil {
		return nil, err
	}

	return message, nil
}
