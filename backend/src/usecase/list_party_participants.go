package usecase

import (
	"context"
	"errors"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var ErrListPartyParticipantsPartyRepositoryNotConfigured = errors.New("party repository is not configured")

var listPartyParticipantsTracer = otel.Tracer("backend/src/usecase/list_party_participants")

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
	ctx, span := listPartyParticipantsTracer.Start(ctx, "ListPartyParticipantsUseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.login_user_id", input.UserID.Value()),
		attribute.String("meshica.party_id", input.PartyID.Value()),
	)

	party, err := u.partyRepository.FindByID(ctx, input.PartyID)
	if err != nil {
		recordListPartyParticipantsUseCaseError(span, err)
		return nil, err
	}

	users, err := party.ListParticipants(input.UserID)
	if err != nil {
		recordListPartyParticipantsUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Int("meshica.participant_count", len(users)))
	return users, nil
}

func recordListPartyParticipantsUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
