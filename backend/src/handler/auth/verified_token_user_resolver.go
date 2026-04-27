package authhandler

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type VerifiedTokenUserResolver interface {
	ResolveUserID(ctx context.Context, token VerifiedToken) (communitymodel.UserID, error)
}
