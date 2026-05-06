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

var ErrListPartiesQueryRepositoryNotConfigured = errors.New("list parties query repository is not configured")

var listPartiesTracer = otel.Tracer("backend/src/usecase/list_parties")

type ListPartiesInput struct {
	UserID interactionmodel.UserID
}

type ListPartiesUseCase interface {
	Execute(ctx context.Context, input ListPartiesInput) ([]interactionrepository.ListPartiesSummary, error)
}

type listPartiesUseCase struct {
	queryRepository interactionrepository.ListPartiesQueryRepository
}

func NewListPartiesUseCase(queryRepository interactionrepository.ListPartiesQueryRepository) ListPartiesUseCase {
	return &listPartiesUseCase{
		queryRepository: queryRepository,
	}
}

func (u *listPartiesUseCase) Execute(ctx context.Context, input ListPartiesInput) ([]interactionrepository.ListPartiesSummary, error) {
	ctx, span := listPartiesTracer.Start(ctx, "ListPartiesUseCase.Execute")
	defer span.End()
	span.SetAttributes(attribute.String("meshica.login_user_id", input.UserID.Value()))

	if u.queryRepository == nil {
		recordListPartiesUseCaseError(span, ErrListPartiesQueryRepositoryNotConfigured)
		return nil, ErrListPartiesQueryRepositoryNotConfigured
	}

	summaries, err := u.queryRepository.ListPartiesByUserID(ctx, input.UserID)
	if err != nil {
		recordListPartiesUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Int("meshica.party_count", len(summaries)))
	return summaries, nil
}

func recordListPartiesUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
