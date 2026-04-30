package repository

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type TagRepository interface {
	FindActive(ctx context.Context) ([]*communitymodel.Tag, error)
	FindByIDs(ctx context.Context, ids []communitymodel.TagID) ([]*communitymodel.Tag, error)
}
