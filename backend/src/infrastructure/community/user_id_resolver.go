package community

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type UserIDResolver struct {
	repository UserIDLookupRepository
}

func NewUserIDResolver(repository UserIDLookupRepository) *UserIDResolver {
	return &UserIDResolver{repository: repository}
}

func (r *UserIDResolver) ResolveUserID(ctx context.Context, externalID string) (communitymodel.UserID, error) {
	return r.repository.FindByExternalID(ctx, externalID)
}
