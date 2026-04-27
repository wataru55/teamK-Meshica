package usecase

import (
	"context"
	"errors"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var ErrUserRepositoryNotConfigured = errors.New("user repository is not configured")
var updateMyProfileTracer = otel.Tracer("backend/src/usecase/update_my_profile")

type UpdateMyProfileInput struct {
	UserID communitymodel.UserID
	Name   *communitymodel.UserName
	Bio    *communitymodel.UserBio
}

type UpdateMyProfileUseCase interface {
	Execute(ctx context.Context, input UpdateMyProfileInput) (*communitymodel.UserProfile, error)
}

type updateMyProfileUseCase struct {
	userRepository         communityrepository.UserRepository
	organizationRepository communityrepository.OrganizationRepository
}

func NewUpdateMyProfileUseCase(
	userRepository communityrepository.UserRepository,
	organizationRepository communityrepository.OrganizationRepository,
) UpdateMyProfileUseCase {
	return &updateMyProfileUseCase{
		userRepository:         userRepository,
		organizationRepository: organizationRepository,
	}
}

func (u *updateMyProfileUseCase) Execute(ctx context.Context, input UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
	ctx, span := updateMyProfileTracer.Start(ctx, "UpdateMyProfileUseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.user_id", input.UserID.Value()),
		attribute.Bool("meshica.has_name", input.Name != nil),
		attribute.Bool("meshica.has_bio", input.Bio != nil),
	)

	if u.userRepository == nil {
		recordUpdateMyProfileUseCaseError(span, ErrUserRepositoryNotConfigured)
		return nil, ErrUserRepositoryNotConfigured
	}

	user, err := u.userRepository.FindByID(ctx, input.UserID)
	if err != nil {
		recordUpdateMyProfileUseCaseError(span, err)
		return nil, err
	}
	if user == nil {
		recordUpdateMyProfileUseCaseError(span, communitymodel.ErrUserNotFound)
		return nil, communitymodel.ErrUserNotFound
	}
	span.SetAttributes(attribute.String("meshica.organization_id", user.OrganizationID().Value()))

	// TODO: avatarPathを対応する
	if err := user.UpdateProfile(input.Name, input.Bio, nil); err != nil {
		recordUpdateMyProfileUseCaseError(span, err)
		return nil, err
	}

	if err := u.userRepository.Save(ctx, user); err != nil {
		recordUpdateMyProfileUseCaseError(span, err)
		return nil, err
	}

	var organization *communitymodel.Organization
	if u.organizationRepository != nil {
		organization, err = u.organizationRepository.FindByID(ctx, user.OrganizationID())
		if err != nil {
			recordUpdateMyProfileUseCaseError(span, err)
			return nil, err
		}
	}

	return &communitymodel.UserProfile{
		User:         user,
		Organization: organization,
	}, nil
}

func recordUpdateMyProfileUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
