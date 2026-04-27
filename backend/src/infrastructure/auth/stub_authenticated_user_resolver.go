package auth

import (
	"context"
	"net/http"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type StubAuthenticatedUserResolver struct {
	userID communitymodel.UserID
}

func NewStubAuthenticatedUserResolver(userID string) (*StubAuthenticatedUserResolver, error) {
	resolvedUserID, err := communitymodel.NewUserID(userID)
	if err != nil {
		return nil, err
	}

	return &StubAuthenticatedUserResolver{userID: resolvedUserID}, nil
}

func (r *StubAuthenticatedUserResolver) Resolve(context.Context, http.Header) (communitymodel.UserID, error) {
	return r.userID, nil
}
