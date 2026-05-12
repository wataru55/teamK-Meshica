package usecase

import (
	"context"
	"errors"
	"strings"

	authv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/auth/v1"
	"github.com/google/uuid"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var (
	ErrSyncIdentityAccessTokenRequired  = errors.New("access token is required")
	ErrSyncIdentityUnauthenticated      = errors.New("unauthenticated")
	ErrSyncIdentityOrganizationNotFound = errors.New("organization not found")
)

var syncIdentityTracer = otel.Tracer("backend/src/usecase/sync_identity")

type SyncIdentityVerifiedProfile struct {
	AuthID string
	Email  string
	Name   string
}

type SyncIdentityTokenVerifier interface {
	VerifyAndFetchProfile(ctx context.Context, accessToken string) (*SyncIdentityVerifiedProfile, error)
}

type SyncIdentityUserRecord struct {
	UserID string
}

type SyncIdentityCreateUserParams struct {
	UserID         string
	AuthID         string
	OrganizationID string
	Email          string
	Name           string
}

type SyncIdentityUserStore interface {
	FindByAuthID(ctx context.Context, authID string) (*SyncIdentityUserRecord, error)
	Create(ctx context.Context, params SyncIdentityCreateUserParams) (*SyncIdentityUserRecord, error)
}

type SyncIdentityOrganizationResolver interface {
	ResolveByEmailDomain(ctx context.Context, email string) (string, error)
}

type SyncIdentityUseCase interface {
	Execute(ctx context.Context, accessToken string) (*authv1.SyncIdentityResponse, error)
}

type syncIdentityUseCase struct {
	tokenVerifier        SyncIdentityTokenVerifier
	userStore            SyncIdentityUserStore
	organizationResolver SyncIdentityOrganizationResolver
}

func NewSyncIdentityUseCase(
	tokenVerifier SyncIdentityTokenVerifier,
	userStore SyncIdentityUserStore,
	organizationResolver SyncIdentityOrganizationResolver,
) SyncIdentityUseCase {
	return &syncIdentityUseCase{
		tokenVerifier:        tokenVerifier,
		userStore:            userStore,
		organizationResolver: organizationResolver,
	}
}

func (u *syncIdentityUseCase) Execute(ctx context.Context, accessToken string) (*authv1.SyncIdentityResponse, error) {
	ctx, span := syncIdentityTracer.Start(ctx, "SyncIdentityUseCase.Execute")
	defer span.End()

	if strings.TrimSpace(accessToken) == "" {
		recordSyncIdentityUseCaseError(span, ErrSyncIdentityAccessTokenRequired)
		return nil, ErrSyncIdentityAccessTokenRequired
	}

	profile, err := u.tokenVerifier.VerifyAndFetchProfile(ctx, accessToken)
	if err != nil {
		recordSyncIdentityUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.String("meshica.email_domain", syncIdentityEmailDomain(profile.Email)))

	existingUser, err := u.userStore.FindByAuthID(ctx, profile.AuthID)
	if err != nil {
		recordSyncIdentityUseCaseError(span, err)
		return nil, err
	}
	if existingUser != nil {
		span.SetAttributes(
			attribute.Bool("meshica.is_new_user", false),
			attribute.String("meshica.user_id", existingUser.UserID),
		)
		return &authv1.SyncIdentityResponse{
			Identity:  &authv1.Identity{UserId: existingUser.UserID},
			IsNewUser: false,
		}, nil
	}

	organizationID, err := u.organizationResolver.ResolveByEmailDomain(ctx, profile.Email)
	if err != nil {
		recordSyncIdentityUseCaseError(span, err)
		return nil, err
	}
	if strings.TrimSpace(organizationID) == "" {
		recordSyncIdentityUseCaseError(span, ErrSyncIdentityOrganizationNotFound)
		return nil, ErrSyncIdentityOrganizationNotFound
	}
	span.SetAttributes(attribute.String("meshica.organization_id", organizationID))

	name := strings.TrimSpace(profile.Name)
	if name == "" {
		name = strings.SplitN(profile.Email, "@", 2)[0]
	}

	createdUser, err := u.userStore.Create(ctx, SyncIdentityCreateUserParams{
		UserID:         uuid.NewString(),
		AuthID:         profile.AuthID,
		OrganizationID: organizationID,
		Email:          profile.Email,
		Name:           name,
	})
	if err != nil {
		recordSyncIdentityUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(
		attribute.Bool("meshica.is_new_user", true),
		attribute.String("meshica.user_id", createdUser.UserID),
	)

	return &authv1.SyncIdentityResponse{
		Identity:  &authv1.Identity{UserId: createdUser.UserID},
		IsNewUser: true,
	}, nil
}

func recordSyncIdentityUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func syncIdentityEmailDomain(email string) string {
	_, domain, ok := strings.Cut(strings.ToLower(strings.TrimSpace(email)), "@")
	if !ok {
		return ""
	}
	return domain
}
