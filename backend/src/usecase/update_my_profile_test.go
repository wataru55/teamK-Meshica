package usecase

import (
	"context"
	"errors"
	"testing"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

func TestUpdateMyProfileUseCaseExecute(t *testing.T) {
	t.Parallel()

	t.Run("updates user and saves it", func(t *testing.T) {
		t.Parallel()

		user := newUsecaseTestUser(t, "user-1", "org-1", "Before Name", "before bio", true)
		organization := newUsecaseTestOrganization(t, "org-1", "新卒研修")
		name, err := communitymodel.NewUserName("After Name")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		bio, err := communitymodel.NewUserBio("after bio")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		saved := false
		useCase := NewUpdateMyProfileUseCase(
			stubUserRepository{
				findByID: func(_ context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
					if id.Value() != "user-1" {
						t.Fatalf("expected user id %q, got %q", "user-1", id.Value())
					}
					return user, nil
				},
				save: func(_ context.Context, got *communitymodel.User) error {
					saved = true
					if got != user {
						t.Fatal("expected saved user to be the same instance")
					}
					return nil
				},
			},
			stubOrganizationRepository{
				findByID: func(_ context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error) {
					if id.Value() != "org-1" {
						t.Fatalf("expected org id %q, got %q", "org-1", id.Value())
					}
					return organization, nil
				},
			},
			stubTagRepository{},
		)

		profile, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-1"),
			Name:   &name,
			Bio:    &bio,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if !saved {
			t.Fatal("expected user to be saved")
		}
		if got := profile.User.Name().Value(); got != "After Name" {
			t.Fatalf("expected name %q, got %q", "After Name", got)
		}
		if got := profile.User.Bio().Value(); got != "after bio" {
			t.Fatalf("expected bio %q, got %q", "after bio", got)
		}
		if profile.Organization != organization {
			t.Fatal("expected organization to be returned")
		}
	})

	t.Run("returns not found when user does not exist", func(t *testing.T) {
		t.Parallel()

		useCase := NewUpdateMyProfileUseCase(
			stubUserRepository{
				findByID: func(context.Context, communitymodel.UserID) (*communitymodel.User, error) {
					return nil, nil
				},
			},
			nil,
			nil,
		)

		_, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-404"),
		})
		if !errors.Is(err, communitymodel.ErrUserNotFound) {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("returns internal setup error when repository is missing", func(t *testing.T) {
		t.Parallel()

		useCase := NewUpdateMyProfileUseCase(nil, nil, nil)

		_, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-1"),
		})
		if !errors.Is(err, ErrUserRepositoryNotConfigured) {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("does not call tag repository when tag_ids is nil", func(t *testing.T) {
		t.Parallel()

		user := newUsecaseTestUser(t, "user-1", "org-1", "Name", "bio", true)
		useCase := NewUpdateMyProfileUseCase(
			stubUserRepository{
				findByID: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.User, error) {
					return user, nil
				},
			},
			nil,
			stubTagRepository{
				findByIDs: func(_ context.Context, _ []communitymodel.TagID) ([]*communitymodel.Tag, error) {
					t.Fatal("expected tag repository to not be called")
					return nil, nil
				},
			},
		)

		_, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-1"),
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("clears tags when empty list is provided without consulting repository", func(t *testing.T) {
		t.Parallel()

		user := newUsecaseTestUser(t, "user-1", "org-1", "Name", "bio", true)
		_ = user.ReplaceTags(newUsecaseTagIDs(t, "tag-1"))

		useCase := NewUpdateMyProfileUseCase(
			stubUserRepository{
				findByID: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.User, error) {
					return user, nil
				},
			},
			nil,
			stubTagRepository{
				findByIDs: func(_ context.Context, _ []communitymodel.TagID) ([]*communitymodel.Tag, error) {
					t.Fatal("expected tag repository to not be called for empty list")
					return nil, nil
				},
			},
		)

		empty := []communitymodel.TagID{}
		_, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-1"),
			TagIDs: &empty,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if len(user.TagIDs()) != 0 {
			t.Fatalf("expected tags to be cleared, got %d", len(user.TagIDs()))
		}
	})

	t.Run("returns ErrTagNotFound when some ids do not exist in master", func(t *testing.T) {
		t.Parallel()

		user := newUsecaseTestUser(t, "user-1", "org-1", "Name", "bio", true)
		ids := newUsecaseTagIDs(t, "tag-1", "tag-missing")

		useCase := NewUpdateMyProfileUseCase(
			stubUserRepository{
				findByID: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.User, error) {
					return user, nil
				},
			},
			nil,
			stubTagRepository{
				findByIDs: func(_ context.Context, _ []communitymodel.TagID) ([]*communitymodel.Tag, error) {
					return []*communitymodel.Tag{newUsecaseTestTag(t, "tag-1", "ラーメン")}, nil
				},
			},
		)

		_, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-1"),
			TagIDs: &ids,
		})
		if !errors.Is(err, communitymodel.ErrTagNotFound) {
			t.Fatalf("expected ErrTagNotFound, got %v", err)
		}
	})

	t.Run("replaces tags when valid ids are provided", func(t *testing.T) {
		t.Parallel()

		user := newUsecaseTestUser(t, "user-1", "org-1", "Name", "bio", true)
		ids := newUsecaseTagIDs(t, "tag-1", "tag-2")

		useCase := NewUpdateMyProfileUseCase(
			stubUserRepository{
				findByID: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.User, error) {
					return user, nil
				},
				save: func(_ context.Context, _ *communitymodel.User) error {
					return nil
				},
			},
			nil,
			stubTagRepository{
				findByIDs: func(_ context.Context, _ []communitymodel.TagID) ([]*communitymodel.Tag, error) {
					return []*communitymodel.Tag{
						newUsecaseTestTag(t, "tag-1", "ラーメン"),
						newUsecaseTestTag(t, "tag-2", "寿司"),
					}, nil
				},
			},
		)

		_, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-1"),
			TagIDs: &ids,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if got := len(user.TagIDs()); got != 2 {
			t.Fatalf("expected 2 tags, got %d", got)
		}
	})

	t.Run("returns ErrTooManyUserTags when more than 5 tags are provided", func(t *testing.T) {
		t.Parallel()

		user := newUsecaseTestUser(t, "user-1", "org-1", "Name", "bio", true)
		ids := newUsecaseTagIDs(t, "tag-1", "tag-2", "tag-3", "tag-4", "tag-5", "tag-6")

		useCase := NewUpdateMyProfileUseCase(
			stubUserRepository{
				findByID: func(_ context.Context, _ communitymodel.UserID) (*communitymodel.User, error) {
					return user, nil
				},
			},
			nil,
			stubTagRepository{
				findByIDs: func(_ context.Context, requested []communitymodel.TagID) ([]*communitymodel.Tag, error) {
					tags := make([]*communitymodel.Tag, 0, len(requested))
					for _, id := range requested {
						tags = append(tags, newUsecaseTestTag(t, id.Value(), "name-"+id.Value()))
					}
					return tags, nil
				},
			},
		)

		_, err := useCase.Execute(context.Background(), UpdateMyProfileInput{
			UserID: communitymodelUserID(t, "user-1"),
			TagIDs: &ids,
		})
		if !errors.Is(err, communitymodel.ErrTooManyUserTags) {
			t.Fatalf("expected ErrTooManyUserTags, got %v", err)
		}
	})
}

func newUsecaseTagIDs(t *testing.T, values ...string) []communitymodel.TagID {
	t.Helper()

	ids := make([]communitymodel.TagID, 0, len(values))
	for _, v := range values {
		id, err := communitymodel.NewTagID(v)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		ids = append(ids, id)
	}
	return ids
}

func newUsecaseTestTag(t *testing.T, id, name string) *communitymodel.Tag {
	t.Helper()

	tagID, err := communitymodel.NewTagID(id)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	tagName, err := communitymodel.NewTagName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	return communitymodel.NewTag(tagID, tagName, communitymodel.NewActiveStatus(true))
}

type stubUserRepository struct {
	findByID func(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error)
	save     func(ctx context.Context, user *communitymodel.User) error
}

func (s stubUserRepository) FindByID(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
	if s.findByID == nil {
		return nil, nil
	}
	return s.findByID(ctx, id)
}

func (s stubUserRepository) Save(ctx context.Context, user *communitymodel.User) error {
	if s.save == nil {
		return nil
	}
	return s.save(ctx, user)
}

type stubOrganizationRepository struct {
	findByID func(ctx context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error)
}

func (s stubOrganizationRepository) FindByID(ctx context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error) {
	if s.findByID == nil {
		return nil, nil
	}
	return s.findByID(ctx, id)
}

type stubTagRepository struct {
	findActive func(ctx context.Context) ([]*communitymodel.Tag, error)
	findByIDs  func(ctx context.Context, ids []communitymodel.TagID) ([]*communitymodel.Tag, error)
}

func (s stubTagRepository) FindActive(ctx context.Context) ([]*communitymodel.Tag, error) {
	if s.findActive == nil {
		return nil, nil
	}
	return s.findActive(ctx)
}

func (s stubTagRepository) FindByIDs(ctx context.Context, ids []communitymodel.TagID) ([]*communitymodel.Tag, error) {
	if s.findByIDs == nil {
		return nil, nil
	}
	return s.findByIDs(ctx, ids)
}

func newUsecaseTestUser(t *testing.T, userID, organizationID, name, bio string, isActive bool) *communitymodel.User {
	t.Helper()

	userName, err := communitymodel.NewUserName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	email, err := communitymodel.NewEmail("test@example.com")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	userBio, err := communitymodel.NewUserBio(bio)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return communitymodel.NewUser(
		communitymodelUserID(t, userID),
		communitymodel.NewOrganizationID(organizationID),
		userName,
		email,
		nil,
		communitymodel.NewActiveStatus(isActive),
		&userBio,
	)
}

func communitymodelUserID(t *testing.T, value string) communitymodel.UserID {
	t.Helper()

	id, err := communitymodel.NewUserID(value)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return id
}

func newUsecaseTestOrganization(t *testing.T, organizationID, name string) *communitymodel.Organization {
	t.Helper()

	orgName, err := communitymodel.NewOrganizationName(name)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return communitymodel.NewOrganization(
		communitymodel.NewOrganizationID(organizationID),
		orgName,
	)
}
