package usecase

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
)

var ErrListPartyMessagesServiceNotConfigured = errors.New("list party messages service is not configured")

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
	return u.service.ListPartyMessages(ctx, interactionservice.ListPartyMessagesInput{
		UserID:          input.UserID,
		PartyID:         input.PartyID,
		Limit:           input.Limit,
		BeforeMessageID: input.BeforeMessageID,
	})
}
