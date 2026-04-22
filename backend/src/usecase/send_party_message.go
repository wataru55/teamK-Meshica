package usecase

import (
	"context"
	"errors"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

var (
	ErrSendPartyMessagePartyRepositoryNotConfigured = errors.New("party repository is not configured")
	ErrSendPartyMessageRepositoryNotConfigured      = errors.New("message repository is not configured")
	ErrSendPartyMessageIDGeneratorNotConfigured     = errors.New("message id generator is not configured")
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
	partyRepository    interactionrepository.PartyRepository
	messageRepository  interactionrepository.MessageRepository
	messageIDGenerator MessageIDGenerator
}

func NewSendPartyMessageUseCase(
	partyRepository interactionrepository.PartyRepository,
	messageRepository interactionrepository.MessageRepository,
	messageIDGenerator MessageIDGenerator,
) (SendPartyMessageUseCase, error) {
	if partyRepository == nil {
		return nil, ErrSendPartyMessagePartyRepositoryNotConfigured
	}
	if messageRepository == nil {
		return nil, ErrSendPartyMessageRepositoryNotConfigured
	}
	if messageIDGenerator == nil {
		return nil, ErrSendPartyMessageIDGeneratorNotConfigured
	}

	return &sendPartyMessageUseCase{
		partyRepository:    partyRepository,
		messageRepository:  messageRepository,
		messageIDGenerator: messageIDGenerator,
	}, nil
}

// REVIEW: messageを送信する前にuserがpartyに属しているかを確認する処理はdomainに切り出すべき
func (u *sendPartyMessageUseCase) Execute(ctx context.Context, input SendPartyMessageInput) (*interactionmodel.Message, error) {
	hasUser, err := u.partyRepository.HasUser(ctx, input.PartyID, input.SenderID)
	if err != nil {
		return nil, err
	}
	if !hasUser {
		return nil, interactionmodel.ErrUserNotInParty
	}

	messageID, err := u.messageIDGenerator.NewMessageID()
	if err != nil {
		return nil, err
	}

	nowUnixMilli := time.Now().UnixMilli()
	message := interactionmodel.NewMessage(
		messageID,
		input.PartyID,
		input.SenderID,
		input.Content,
		nowUnixMilli,
		nowUnixMilli,
	)

	if err := u.messageRepository.Create(ctx, message); err != nil {
		return nil, err
	}

	return message, nil
}
