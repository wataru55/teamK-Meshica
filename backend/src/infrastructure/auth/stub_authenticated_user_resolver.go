package auth

import (
	"context"
	"errors"
	"net/http"
	"strings"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type StubAuthenticatedUserResolver struct{}

func NewStubAuthenticatedUserResolver() *StubAuthenticatedUserResolver {
	return &StubAuthenticatedUserResolver{}
}

func (r *StubAuthenticatedUserResolver) Resolve(_ context.Context, header http.Header) (communitymodel.UserID, error) {
	value := strings.TrimSpace(header.Get("Authorization"))
	if value == "" {
		return communitymodel.UserID{}, errors.New("authorization header is required")
	}

	fields := strings.Fields(value)
	if len(fields) == 0 || !strings.EqualFold(fields[0], "Bearer") {
		return communitymodel.UserID{}, errors.New("authorization header must use bearer token")
	}
	if len(fields) == 1 {
		return communitymodel.UserID{}, errors.New("authorization token is required")
	}
	token := fields[1]

	return communitymodel.NewUserID(token)
}
