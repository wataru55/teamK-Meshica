package usecase

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var ErrListPartyMessagesServiceNotConfigured = errors.New("list party messages service is not configured")

var listPartyMessagesTracer = otel.Tracer("backend/src/usecase/list_party_messages")

type ListPartyMessagesInput struct {
	UserID          interactionmodel.UserID
	PartyID         interactionmodel.PartyID
	Limit           int32
	BeforeMessageID *interactionmodel.MessageID
}

type ListPartyMessagesUseCase interface {
	Execute(ctx context.Context, input ListPartyMessagesInput) ([]*interactionmodel.Message, error)
}

type listPartyMessagesUseCase struct {
	service interactionservice.ListPartyMessagesService
}

func NewListPartyMessagesUseCase(
	service interactionservice.ListPartyMessagesService,
) (ListPartyMessagesUseCase, error) {
	if service == nil {
		return nil, ErrListPartyMessagesServiceNotConfigured
	}

	return &listPartyMessagesUseCase{service: service}, nil
}

func (u *listPartyMessagesUseCase) Execute(
	ctx context.Context,
	input ListPartyMessagesInput,
) ([]*interactionmodel.Message, error) {
	ctx, span := listPartyMessagesTracer.Start(ctx, "ListPartyMessagesUseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.login_user_id", input.UserID.Value()),
		attribute.String("meshica.party_id", input.PartyID.Value()),
		attribute.Int64("meshica.limit", int64(input.Limit)),
		attribute.Bool("meshica.has_before_message_id", input.BeforeMessageID != nil),
	)

	messages, err := u.service.ListPartyMessages(ctx, interactionservice.ListPartyMessagesInput{
		UserID:          input.UserID,
		PartyID:         input.PartyID,
		Limit:           input.Limit,
		BeforeMessageID: input.BeforeMessageID,
	})
	if err != nil {
		recordListPartyMessagesUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Int("meshica.message_count", len(messages)))
	return messages, nil
}

func recordListPartyMessagesUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
