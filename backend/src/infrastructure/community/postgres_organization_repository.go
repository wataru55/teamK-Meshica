package community

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
)

var organizationRepositoryTracer = otel.Tracer("backend/src/infrastructure/community/organization_repository")

type PostgresOrganizationRepository struct {
	db *sqlx.DB
}

type organizationRow struct {
	ID   string `db:"id"`
	Name string `db:"name"`
}

func NewPostgresOrganizationRepository(db *sqlx.DB) *PostgresOrganizationRepository {
	return &PostgresOrganizationRepository{db: db}
}

func (r *PostgresOrganizationRepository) FindByID(ctx context.Context, id communitymodel.OrganizationID) (*communitymodel.Organization, error) {
	ctx, span := organizationRepositoryTracer.Start(ctx, "PostgresOrganizationRepository.FindByID")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
		attribute.String("meshica.organization_id", id.Value()),
	)

	const query = `
SELECT
	id,
	name
FROM organizations
WHERE id = $1
`

	var row organizationRow
	if err := r.db.GetContext(ctx, &row, query, id.Value()); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return nil, err
	}

	organization, err := row.toDomain()
	if err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return nil, err
	}

	return organization, nil
}

func (r organizationRow) toDomain() (*communitymodel.Organization, error) {
	name, err := communitymodel.NewOrganizationName(r.Name)
	if err != nil {
		return nil, err
	}

	return communitymodel.NewOrganization(
		communitymodel.NewOrganizationID(r.ID),
		name,
	), nil
}
