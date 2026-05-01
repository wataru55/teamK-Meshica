package service

import adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"

type AdminPolicy struct{}

func NewAdminPolicy() *AdminPolicy {
	return &AdminPolicy{}
}

func (p *AdminPolicy) CanUseAdmin(user *adminmodel.User) bool {
	return user != nil &&
		user.IsActive().IsActive() &&
		(user.IsSystemAdmin().IsSystemAdmin() || user.IsOrganizationAdmin().IsOrganizationAdmin())
}

func (p *AdminPolicy) CanAccessSystem(executor *adminmodel.User) error {
	if !p.CanUseAdmin(executor) || !executor.IsSystemAdmin().IsSystemAdmin() {
		return adminmodel.ErrAdminPermissionDenied
	}
	return nil
}

func (p *AdminPolicy) CanAccessOrganization(
	executor *adminmodel.User,
	organizationID adminmodel.OrganizationID,
) error {
	if !p.CanUseAdmin(executor) {
		return adminmodel.ErrAdminPermissionDenied
	}
	if executor.IsSystemAdmin().IsSystemAdmin() {
		return nil
	}
	if executor.IsOrganizationAdmin().IsOrganizationAdmin() && executor.OrganizationID().Equal(organizationID) {
		return nil
	}

	return adminmodel.ErrAdminPermissionDenied
}
