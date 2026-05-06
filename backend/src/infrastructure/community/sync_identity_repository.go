package community

import (
	"context"
	"database/sql"
	"errors"
	"strings"

	"github.com/jmoiron/sqlx"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var syncIdentityRepositoryTracer = otel.Tracer("backend/src/infrastructure/community/sync_identity_repository")

type SyncIdentityRepository struct {
	db *sqlx.DB
}

func NewSyncIdentityRepository(db *sqlx.DB) *SyncIdentityRepository {
	return &SyncIdentityRepository{db: db}
}

func (r *SyncIdentityRepository) FindByAuthID(ctx context.Context, authID string) (*usecase.SyncIdentityUserRecord, error) {
	ctx, span := syncIdentityRepositoryTracer.Start(ctx, "SyncIdentityRepository.FindByAuthID")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
	)

	const query = `
SELECT id
FROM users
WHERE auth_id = $1
`

	var userID string
	if err := r.db.GetContext(ctx, &userID, query, authID); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			span.SetAttributes(attribute.Bool("meshica.user_found", false))
			return nil, nil
		}
		recordSyncIdentityRepositoryError(span, err)
		return nil, err
	}
	span.SetAttributes(
		attribute.Bool("meshica.user_found", true),
		attribute.String("meshica.user_id", userID),
	)

	return &usecase.SyncIdentityUserRecord{UserID: userID}, nil
}

func (r *SyncIdentityRepository) Create(ctx context.Context, params usecase.SyncIdentityCreateUserParams) (*usecase.SyncIdentityUserRecord, error) {
	ctx, span := syncIdentityRepositoryTracer.Start(ctx, "SyncIdentityRepository.Create")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "INSERT"),
		attribute.String("meshica.user_id", params.UserID),
		attribute.String("meshica.organization_id", params.OrganizationID),
	)

	const query = `
INSERT INTO users (
	id,
	auth_id,
	organization_id,
	name,
	email,
	match_making_status,
	is_system_admin,
	is_organization_admin,
	is_active
)
VALUES ($1, $2, $3, $4, $5, 'none', FALSE, FALSE, TRUE)
`

	if _, err := r.db.ExecContext(
		ctx,
		query,
		params.UserID,
		params.AuthID,
		params.OrganizationID,
		params.Name,
		params.Email,
	); err != nil {
		recordSyncIdentityRepositoryError(span, err)
		return nil, err
	}

	return &usecase.SyncIdentityUserRecord{UserID: params.UserID}, nil
}

func (r *SyncIdentityRepository) ResolveByEmailDomain(ctx context.Context, email string) (string, error) {
	ctx, span := syncIdentityRepositoryTracer.Start(ctx, "SyncIdentityRepository.ResolveByEmailDomain")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
		attribute.String("meshica.email_domain", syncIdentityRepositoryEmailDomain(email)),
	)

	const query = `
SELECT id
FROM organizations
WHERE domain = split_part($1, '@', 2)
`

	var organizationID string
	if err := r.db.GetContext(ctx, &organizationID, query, email); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			span.SetAttributes(attribute.Bool("meshica.organization_found", false))
			return "", nil
		}
		recordSyncIdentityRepositoryError(span, err)
		return "", err
	}
	span.SetAttributes(
		attribute.Bool("meshica.organization_found", true),
		attribute.String("meshica.organization_id", organizationID),
	)

	return organizationID, nil
}

func recordSyncIdentityRepositoryError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func syncIdentityRepositoryEmailDomain(email string) string {
	_, domain, ok := strings.Cut(strings.ToLower(strings.TrimSpace(email)), "@")
	if !ok {
		return ""
	}
	return domain
}
