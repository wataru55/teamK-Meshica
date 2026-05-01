package service

import (
	"errors"
	"testing"

	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
)

func TestAdminPolicyCanUseAdmin(t *testing.T) {
	t.Parallel()

	policy := NewAdminPolicy()

	tests := []struct {
		name string
		user *adminmodel.User
		want bool
	}{
		{
			name: "system admin",
			user: newTestUser(t, "admin-1", "org-1", true, true, false),
			want: true,
		},
		{
			name: "organization admin",
			user: newTestUser(t, "admin-1", "org-1", true, false, true),
			want: true,
		},
		{
			name: "inactive system admin",
			user: newTestUser(t, "admin-1", "org-1", false, true, false),
			want: false,
		},
		{
			name: "non admin",
			user: newTestUser(t, "user-1", "org-1", true, false, false),
			want: false,
		},
		{
			name: "nil user",
			want: false,
		},
	}

	for _, tt := range tests {
		tt := tt
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			if got := policy.CanUseAdmin(tt.user); got != tt.want {
				t.Fatalf("expected %v, got %v", tt.want, got)
			}
		})
	}
}

func TestAdminPolicyCanAccessSystem(t *testing.T) {
	t.Parallel()

	policy := NewAdminPolicy()

	t.Run("system admin can access system", func(t *testing.T) {
		t.Parallel()

		executor := newTestUser(t, "admin-1", "org-1", true, true, false)

		if err := policy.CanAccessSystem(executor); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("organization admin cannot access system", func(t *testing.T) {
		t.Parallel()

		executor := newTestUser(t, "admin-1", "org-1", true, false, true)

		err := policy.CanAccessSystem(executor)
		if !errors.Is(err, adminmodel.ErrAdminPermissionDenied) {
			t.Fatalf("expected error %v, got %v", adminmodel.ErrAdminPermissionDenied, err)
		}
	})

	t.Run("inactive system admin cannot access system", func(t *testing.T) {
		t.Parallel()

		executor := newTestUser(t, "admin-1", "org-1", false, true, false)

		err := policy.CanAccessSystem(executor)
		if !errors.Is(err, adminmodel.ErrAdminPermissionDenied) {
			t.Fatalf("expected error %v, got %v", adminmodel.ErrAdminPermissionDenied, err)
		}
	})

	t.Run("nil executor cannot access system", func(t *testing.T) {
		t.Parallel()

		err := policy.CanAccessSystem(nil)
		if !errors.Is(err, adminmodel.ErrAdminPermissionDenied) {
			t.Fatalf("expected error %v, got %v", adminmodel.ErrAdminPermissionDenied, err)
		}
	})
}

func TestAdminPolicyCanAccessOrganization(t *testing.T) {
	t.Parallel()

	policy := NewAdminPolicy()

	t.Run("system admin can access any organization", func(t *testing.T) {
		t.Parallel()

		executor := newTestUser(t, "admin-1", "org-1", true, true, false)
		organizationID := adminmodel.NewOrganizationID("org-2")

		if err := policy.CanAccessOrganization(executor, organizationID); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("organization admin can access own organization", func(t *testing.T) {
		t.Parallel()

		executor := newTestUser(t, "admin-1", "org-1", true, false, true)
		organizationID := adminmodel.NewOrganizationID("org-1")

		if err := policy.CanAccessOrganization(executor, organizationID); err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
	})

	t.Run("organization admin cannot access another organization", func(t *testing.T) {
		t.Parallel()

		executor := newTestUser(t, "admin-1", "org-1", true, false, true)
		err := policy.CanAccessOrganization(executor, adminmodel.NewOrganizationID("org-2"))
		if !errors.Is(err, adminmodel.ErrAdminPermissionDenied) {
			t.Fatalf("expected error %v, got %v", adminmodel.ErrAdminPermissionDenied, err)
		}
	})

	t.Run("non admin cannot access organization", func(t *testing.T) {
		t.Parallel()

		executor := newTestUser(t, "user-1", "org-1", true, false, false)

		err := policy.CanAccessOrganization(executor, adminmodel.NewOrganizationID("org-1"))
		if !errors.Is(err, adminmodel.ErrAdminPermissionDenied) {
			t.Fatalf("expected error %v, got %v", adminmodel.ErrAdminPermissionDenied, err)
		}
	})

	t.Run("nil executor cannot access organization", func(t *testing.T) {
		t.Parallel()

		err := policy.CanAccessOrganization(nil, adminmodel.NewOrganizationID("org-1"))
		if !errors.Is(err, adminmodel.ErrAdminPermissionDenied) {
			t.Fatalf("expected error %v, got %v", adminmodel.ErrAdminPermissionDenied, err)
		}
	})
}

func newTestUser(
	t *testing.T,
	userID string,
	organizationID string,
	isActive bool,
	isSystemAdmin bool,
	isOrganizationAdmin bool,
) *adminmodel.User {
	t.Helper()

	id, err := adminmodel.NewUserID(userID)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	name, err := adminmodel.NewUserName("Meshica Taro")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	email, err := adminmodel.NewEmail("taro@example.com")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	return adminmodel.NewUser(
		id,
		adminmodel.NewOrganizationID(organizationID),
		name,
		email,
		adminmodel.NewActiveStatus(isActive),
		adminmodel.NewSystemAdminStatus(isSystemAdmin),
		adminmodel.NewOrganizationAdminStatus(isOrganizationAdmin),
	)
}
