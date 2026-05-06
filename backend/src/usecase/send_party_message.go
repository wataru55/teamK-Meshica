package usecase

import (
	"context"
	"errors"
	"time"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var (
	ErrSendPartyMessagePartyRepositoryNotConfigured = errors.New("party repository is not configured")
	ErrSendPartyMessageRepositoryNotConfigured      = errors.New("message repository is not configured")
	ErrSendPartyMessageIDGeneratorNotConfigured     = errors.New("message id generator is not configured")
)

var sendPartyMessageTracer = otel.Tracer("backend/src/usecase/send_party_message")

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

func (u *sendPartyMessageUseCase) Execute(ctx context.Context, input SendPartyMessageInput) (*interactionmodel.Message, error) {
	ctx, span := sendPartyMessageTracer.Start(ctx, "SendPartyMessageUseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.party_id", input.PartyID.Value()),
		attribute.String("meshica.login_user_id", input.SenderID.Value()),
		attribute.Bool("meshica.has_content", input.Content != nil),
	)

	messageID, err := u.messageIDGenerator.NewMessageID()
	if err != nil {
		recordSendPartyMessageUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.String("meshica.message_id", messageID.Value()))

	party, err := u.partyRepository.FindByID(ctx, input.PartyID)
	if err != nil {
		recordSendPartyMessageUseCaseError(span, err)
		return nil, err
	}

	nowUnixMilli := time.Now().UnixMilli()
	message, err := party.SendMessage(
		messageID,
		input.SenderID,
		input.Content,
		nowUnixMilli,
		nowUnixMilli,
	)
	if err != nil {
		recordSendPartyMessageUseCaseError(span, err)
		return nil, err
	}

	if err := u.messageRepository.Create(ctx, message); err != nil {
		recordSendPartyMessageUseCaseError(span, err)
		return nil, err
	}

	return message, nil
}

func recordSendPartyMessageUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
