package model

import (
	"errors"
	"testing"
)

func TestNewOrganization(t *testing.T) {
	t.Parallel()

	orgName, err := NewOrganizationName("新卒研修")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	org := NewOrganization(NewOrganizationID("org-1"), orgName)

	if got := org.ID().Value(); got != "org-1" {
		t.Fatalf("expected org id %q, got %q", "org-1", got)
	}
	if got := org.Name().Value(); got != "新卒研修" {
		t.Fatalf("expected org name %q, got %q", "新卒研修", got)
	}
}

func TestNewUserAndGetters(t *testing.T) {
	t.Parallel()

	user := newTestUser(t, true)

	if got := user.ID().Value(); got != "user-1" {
		t.Fatalf("expected user id %q, got %q", "user-1", got)
	}
	if got := user.OrganizationID().Value(); got != "org-1" {
		t.Fatalf("expected organization id %q, got %q", "org-1", got)
	}
	if got := user.Name().Value(); got != "Meshica Taro" {
		t.Fatalf("expected name %q, got %q", "Meshica Taro", got)
	}
	if got := user.Email().Value(); got != "taro@example.com" {
		t.Fatalf("expected email %q, got %q", "taro@example.com", got)
	}
	if user.AvatarPath() == nil {
		t.Fatal("expected avatar path to be present")
	}
	if got := user.AvatarPath().Value(); got != "/avatars/user-1.png" {
		t.Fatalf("expected avatar path %q, got %q", "/avatars/user-1.png", got)
	}
	if !user.IsActive().Value() {
		t.Fatal("expected user to be active")
	}
	if user.Bio() == nil {
		t.Fatal("expected bio to be present")
	}
	if got := user.Bio().Value(); got != "よろしくお願いします" {
		t.Fatalf("expected bio %q, got %q", "よろしくお願いします", got)
	}
}

func TestUserUpdateProfile(t *testing.T) {
	t.Parallel()

	newBio, err := NewUserBio("部署横断でつながりたいです。")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	newAvatarPath, err := NewAvatarPath("/avatars/user-2.png")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	t.Run("active user", func(t *testing.T) {
		t.Parallel()

		user := newTestUser(t, true)
		newName, err := NewUserName("Meshica Jiro")
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		if err := user.UpdateProfile(&newName, &newBio, &newAvatarPath); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		if got := user.Name().Value(); got != newName.Value() {
			t.Fatalf("expected name %q, got %q", newName.Value(), got)
		}
		if user.Bio() == nil {
			t.Fatal("expected bio to be present")
		}
		if got := user.Bio().Value(); got != newBio.Value() {
			t.Fatalf("expected bio %q, got %q", newBio.Value(), got)
		}
		if user.AvatarPath() == nil {
			t.Fatal("expected avatar path to be present")
		}
		if got := user.AvatarPath().Value(); got != newAvatarPath.Value() {
			t.Fatalf("expected avatar path %q, got %q", newAvatarPath.Value(), got)
		}
	})

	t.Run("inactive user", func(t *testing.T) {
		t.Parallel()

		user := newTestUser(t, false)
		beforeBio := user.Bio().Value()
		beforeAvatarPath := user.AvatarPath().Value()

		err := user.UpdateProfile(nil, &newBio, &newAvatarPath)
		if !errors.Is(err, ErrInactiveUserProfileUpdate) {
			t.Fatalf("unexpected error: %v", err)
		}

		if got := user.Bio().Value(); got != beforeBio {
			t.Fatalf("expected bio to remain %q, got %q", beforeBio, got)
		}
		if got := user.AvatarPath().Value(); got != beforeAvatarPath {
			t.Fatalf("expected avatar path to remain %q, got %q", beforeAvatarPath, got)
		}
	})
}

func TestUserReplaceTags(t *testing.T) {
	t.Parallel()

	t.Run("replaces tags up to 5", func(t *testing.T) {
		t.Parallel()

		user := newTestUser(t, true)
		ids := newTestTagIDs(t, "tag-1", "tag-2", "tag-3", "tag-4", "tag-5")

		if err := user.ReplaceTags(ids); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		got := user.TagIDs()
		if len(got) != 5 {
			t.Fatalf("expected 5 tags, got %d", len(got))
		}
	})

	t.Run("empty list clears tags", func(t *testing.T) {
		t.Parallel()

		user := newTestUser(t, true)
		_ = user.ReplaceTags(newTestTagIDs(t, "tag-1"))

		if err := user.ReplaceTags(nil); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		if got := user.TagIDs(); len(got) != 0 {
			t.Fatalf("expected tags to be cleared, got %d", len(got))
		}
	})

	t.Run("rejects more than 5 tags", func(t *testing.T) {
		t.Parallel()

		user := newTestUser(t, true)
		ids := newTestTagIDs(t, "tag-1", "tag-2", "tag-3", "tag-4", "tag-5", "tag-6")

		err := user.ReplaceTags(ids)
		if !errors.Is(err, ErrTooManyUserTags) {
			t.Fatalf("expected ErrTooManyUserTags, got %v", err)
		}
		if got := user.TagIDs(); len(got) != 0 {
			t.Fatalf("expected tags to remain unchanged, got %d", len(got))
		}
	})

	t.Run("rejects duplicate ids", func(t *testing.T) {
		t.Parallel()

		user := newTestUser(t, true)
		ids := newTestTagIDs(t, "tag-1", "tag-1")

		err := user.ReplaceTags(ids)
		if !errors.Is(err, ErrDuplicateUserTag) {
			t.Fatalf("expected ErrDuplicateUserTag, got %v", err)
		}
	})

	t.Run("rejects update on inactive user", func(t *testing.T) {
		t.Parallel()

		user := newTestUser(t, false)

		err := user.ReplaceTags(newTestTagIDs(t, "tag-1"))
		if !errors.Is(err, ErrInactiveUserTagUpdate) {
			t.Fatalf("expected ErrInactiveUserTagUpdate, got %v", err)
		}
	})

	t.Run("returned slice is a defensive copy", func(t *testing.T) {
		t.Parallel()

		user := newTestUser(t, true)
		_ = user.ReplaceTags(newTestTagIDs(t, "tag-1"))

		got := user.TagIDs()
		got[0], _ = NewTagID("mutated")

		if user.TagIDs()[0].Value() != "tag-1" {
			t.Fatal("expected internal state to be protected from external mutation")
		}
	})
}

func newTestTagIDs(t *testing.T, values ...string) []TagID {
	t.Helper()

	ids := make([]TagID, 0, len(values))
	for _, v := range values {
		id, err := NewTagID(v)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		ids = append(ids, id)
	}
	return ids
}

func TestUserProfile(t *testing.T) {
	t.Parallel()

	user := newTestUser(t, true)
	orgName, err := NewOrganizationName("新卒研修")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	org := NewOrganization(NewOrganizationID("org-1"), orgName)

	profile := &UserProfile{
		User:         user,
		Organization: org,
	}

	if profile.User != user {
		t.Fatal("expected user to be stored in profile")
	}
	if profile.Organization != org {
		t.Fatal("expected organization to be stored in profile")
	}
}

func newTestUser(t *testing.T, isActive bool) *User {
	t.Helper()

	userName, err := NewUserName("Meshica Taro")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	email, err := NewEmail("taro@example.com")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	avatarPath, err := NewAvatarPath("/avatars/user-1.png")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	bio, err := NewUserBio("よろしくお願いします")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	userID, err := NewUserID("user-1")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return NewUser(
		userID,
		NewOrganizationID("org-1"),
		userName,
		email,
		&avatarPath,
		NewActiveStatus(isActive),
		&bio,
	)
}
