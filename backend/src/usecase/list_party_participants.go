package usecase

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
)

var ErrListPartyParticipantsServiceNotConfigured = errors.New("list party participants service is not configured")

type ListPartyParticipantsInput struct {
	UserID  interactionmodel.UserID
	PartyID interactionmodel.PartyID
}

type ListPartyParticipantsUseCase interface {
	Execute(ctx context.Context, input ListPartyParticipantsInput) ([]interactionmodel.User, error)
}

type listPartyParticipantsUseCase struct {
	service interactionservice.ListPartyParticipantsService
}

func NewListPartyParticipantsUseCase(
	service interactionservice.ListPartyParticipantsService,
) (ListPartyParticipantsUseCase, error) {
	if service == nil {
		return nil, ErrListPartyParticipantsServiceNotConfigured
	}

	return &listPartyParticipantsUseCase{service: service}, nil
}

func (u *listPartyParticipantsUseCase) Execute(
	ctx context.Context,
	input ListPartyParticipantsInput,
) ([]interactionmodel.User, error) {
	return u.service.ListPartyParticipants(ctx, interactionservice.ListPartyParticipantsInput{
		UserID:  input.UserID,
		PartyID: input.PartyID,
	})
}
