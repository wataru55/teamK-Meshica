package auth

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
)

type VerifiedTokenUserResolver struct {
	idExtractor    authhandler.IDExtractor
	userIDResolver authhandler.UserIdResolver
}

func NewVerifiedTokenUserResolver(
	idExtractor authhandler.IDExtractor,
	userIDResolver authhandler.UserIdResolver,
) *VerifiedTokenUserResolver {
	return &VerifiedTokenUserResolver{
		idExtractor:    idExtractor,
		userIDResolver: userIDResolver,
	}
}

func (r *VerifiedTokenUserResolver) ResolveUserID(ctx context.Context, token authhandler.VerifiedToken) (communitymodel.UserID, error) {
	externalID, err := r.idExtractor.ExtractID(token)
	if err != nil {
		return communitymodel.UserID{}, err
	}

	return r.userIDResolver.ResolveUserID(ctx, externalID)
}
