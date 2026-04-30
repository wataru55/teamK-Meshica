package auth

import (
	"context"
	"net/http"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
)

type AuthenticatedUserResolver struct {
	tokenVerifier             authhandler.TokenVerifier
	verifiedTokenUserResolver authhandler.VerifiedTokenUserResolver
}

func NewAuthenticatedUserResolver(
	tokenVerifier authhandler.TokenVerifier,
	verifiedTokenUserResolver authhandler.VerifiedTokenUserResolver,
) *AuthenticatedUserResolver {
	return &AuthenticatedUserResolver{
		tokenVerifier:             tokenVerifier,
		verifiedTokenUserResolver: verifiedTokenUserResolver,
	}
}

func (r *AuthenticatedUserResolver) Resolve(ctx context.Context, header http.Header) (communitymodel.UserID, error) {
	token, err := r.tokenVerifier.Verify(ctx, header)
	if err != nil {
		return communitymodel.UserID{}, err
	}

	return r.verifiedTokenUserResolver.ResolveUserID(ctx, token)
}
