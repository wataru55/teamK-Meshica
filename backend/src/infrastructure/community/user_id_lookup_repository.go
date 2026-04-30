package community

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
)

type UserIDLookupRepository interface {
	FindByExternalID(ctx context.Context, externalID string) (communitymodel.UserID, error)
}

type PostgresUserIDLookupRepository struct {
	db *sqlx.DB
}

func NewPostgresUserIDLookupRepository(db *sqlx.DB) *PostgresUserIDLookupRepository {
	return &PostgresUserIDLookupRepository{db: db}
}

func (r *PostgresUserIDLookupRepository) FindByExternalID(ctx context.Context, externalID string) (communitymodel.UserID, error) {
	ctx, span := userRepositoryTracer.Start(ctx, "PostgresUserIDLookupRepository.FindByExternalID")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
		attribute.String("meshica.external_id", externalID),
	)

	const query = `
SELECT id
FROM users
WHERE auth_id = $1
`

	var userID string
	if err := r.db.GetContext(ctx, &userID, query, externalID); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return communitymodel.UserID{}, communitymodel.ErrUserNotFound
		}
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return communitymodel.UserID{}, err
	}

	resolvedUserID, err := communitymodel.NewUserID(userID)
	if err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return communitymodel.UserID{}, err
	}
	span.SetAttributes(attribute.String("meshica.user_id", resolvedUserID.Value()))

	return resolvedUserID, nil
}
