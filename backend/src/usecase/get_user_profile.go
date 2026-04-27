package usecase

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var getUserProfileTracer = otel.Tracer("backend/src/usecase/get_user_profile")

type GetUserProfileInput struct {
	LoginUserID communitymodel.UserID
	UserID      communitymodel.UserID
}

type GetUserProfileUseCase interface {
	Execute(ctx context.Context, input GetUserProfileInput) (*communitymodel.UserProfile, error)
}

type getUserProfileUseCase struct {
	userProfileQueryRepository communityrepository.UserProfileQueryRepository
	userRepository             communityrepository.UserRepository
}

func NewGetUserProfileUseCase(
	userProfileQueryRepository communityrepository.UserProfileQueryRepository,
	userRepository communityrepository.UserRepository,
) GetUserProfileUseCase {
	return &getUserProfileUseCase{
		userProfileQueryRepository: userProfileQueryRepository,
		userRepository:             userRepository,
	}
}

func (u *getUserProfileUseCase) Execute(ctx context.Context, input GetUserProfileInput) (*communitymodel.UserProfile, error) {
	ctx, span := getUserProfileTracer.Start(ctx, "GetUserProfileUseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.login_user_id", input.LoginUserID.Value()),
		attribute.String("meshica.user_id", input.UserID.Value()),
	)

	loginUser, err := u.userRepository.FindByID(ctx, input.LoginUserID)
	if err != nil {
		recordGetUserProfileUseCaseError(span, err)
		return nil, err
	}
	if loginUser == nil {
		recordGetUserProfileUseCaseError(span, communitymodel.ErrUserNotFound)
		return nil, communitymodel.ErrUserNotFound
	}

	profile, err := u.userProfileQueryRepository.FindByUserID(ctx, input.UserID)
	if err != nil {
		recordGetUserProfileUseCaseError(span, err)
		return nil, err
	}
	if profile == nil {
		recordGetUserProfileUseCaseError(span, communitymodel.ErrUserProfileNotFound)
		return nil, communitymodel.ErrUserProfileNotFound
	}

	if !loginUser.OrganizationID().Equal(profile.User.OrganizationID()) {
		recordGetUserProfileUseCaseError(span, communitymodel.ErrUserProfileForbidden)
		return nil, communitymodel.ErrUserProfileForbidden
	}
	span.SetAttributes(
		attribute.String("meshica.organization_id", profile.User.OrganizationID().Value()),
		attribute.Bool("meshica.is_login_user", loginUser.ID().Equal(profile.User.ID())),
	)

	return profile, nil
}

func recordGetUserProfileUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
