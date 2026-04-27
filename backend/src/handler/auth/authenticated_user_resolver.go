package authhandler

import (
	"context"
	"net/http"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type AuthenticatedUserResolver interface {
	Resolve(ctx context.Context, header http.Header) (communitymodel.UserID, error)
}
