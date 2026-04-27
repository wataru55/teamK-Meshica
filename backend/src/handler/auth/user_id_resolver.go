package authhandler

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type UserIdResolver interface {
	ResolveUserID(ctx context.Context, externalID string) (communitymodel.UserID, error)
}
