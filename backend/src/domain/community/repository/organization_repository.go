package repository

import "context"

import communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"

type OrganizationRepository interface {
	FindByID(ctx context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error)
}
