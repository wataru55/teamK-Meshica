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
	TagIDs *[]communitymodel.TagID
}

type UpdateMyProfileUseCase interface {
	Execute(ctx context.Context, input UpdateMyProfileInput) (*communitymodel.UserProfile, error)
}

type updateMyProfileUseCase struct {
	userRepository         communityrepository.UserRepository
	organizationRepository communityrepository.OrganizationRepository
	tagRepository          communityrepository.TagRepository
}

func NewUpdateMyProfileUseCase(
	userRepository communityrepository.UserRepository,
	organizationRepository communityrepository.OrganizationRepository,
	tagRepository communityrepository.TagRepository,
) UpdateMyProfileUseCase {
	return &updateMyProfileUseCase{
		userRepository:         userRepository,
		organizationRepository: organizationRepository,
		tagRepository:          tagRepository,
	}
}

func (u *updateMyProfileUseCase) Execute(ctx context.Context, input UpdateMyProfileInput) (*communitymodel.UserProfile, error) {
	ctx, span := updateMyProfileTracer.Start(ctx, "UpdateMyProfileUseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.user_id", input.UserID.Value()),
		attribute.Bool("meshica.has_name", input.Name != nil),
		attribute.Bool("meshica.has_bio", input.Bio != nil),
		attribute.Bool("meshica.has_tag_ids", input.TagIDs != nil),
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

	if input.TagIDs != nil {
		if err := u.applyTagReplacement(ctx, user, *input.TagIDs); err != nil {
			recordUpdateMyProfileUseCaseError(span, err)
			return nil, err
		}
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

// applyTagReplacement validates that all requested tag IDs exist in the master,
// then replaces the user's tags with them.
func (u *updateMyProfileUseCase) applyTagReplacement(
	ctx context.Context,
	user *communitymodel.User,
	tagIDs []communitymodel.TagID,
) error {
	if len(tagIDs) > 0 {
		if u.tagRepository == nil {
			return ErrUserRepositoryNotConfigured
		}
		tags, err := u.tagRepository.FindByIDs(ctx, tagIDs)
		if err != nil {
			return err
		}
		if err := assertAllTagsExist(tagIDs, tags); err != nil {
			return err
		}
	}

	return user.ReplaceTags(tagIDs)
}

func assertAllTagsExist(
	requested []communitymodel.TagID,
	resolved []*communitymodel.Tag,
) error {
	if len(resolved) != len(requested) {
		return communitymodel.ErrTagNotFound
	}

	byID := make(map[string]*communitymodel.Tag, len(resolved))
	for _, tag := range resolved {
		byID[tag.ID().Value()] = tag
	}

	for _, id := range requested {
		if _, ok := byID[id.Value()]; !ok {
			return communitymodel.ErrTagNotFound
		}
	}

	return nil
}

func recordUpdateMyProfileUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
