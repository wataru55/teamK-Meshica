package interaction

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var partyRepositoryTracer = otel.Tracer("backend/src/infrastructure/interaction/party_repository")

type PostgresPartyRepository struct {
	db *sqlx.DB
}

type partyRow struct {
	ID              string `db:"id"`
	Status          string `db:"status"`
	CreatedAtUnixMs int64  `db:"created_at_unix_ms"`
	UpdatedAtUnixMs int64  `db:"updated_at_unix_ms"`
}

type partyMemberRow struct {
	ID         string         `db:"id"`
	Name       string         `db:"name"`
	AvatarPath sql.NullString `db:"avatar_path"`
}

func NewPostgresPartyRepository(db *sqlx.DB) *PostgresPartyRepository {
	return &PostgresPartyRepository{db: db}
}

func (r *PostgresPartyRepository) FindByID(
	ctx context.Context,
	id interactionmodel.PartyID,
) (*interactionmodel.Party, error) {
	ctx, span := partyRepositoryTracer.Start(ctx, "PostgresPartyRepository.FindByID")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
		attribute.String("meshica.party_id", id.Value()),
	)

	const partyQuery = `
SELECT
	p.id,
	p.status,
	CAST(EXTRACT(EPOCH FROM p.created_at) * 1000 AS BIGINT) AS created_at_unix_ms,
	CAST(EXTRACT(EPOCH FROM p.updated_at) * 1000 AS BIGINT) AS updated_at_unix_ms
FROM parties AS p
WHERE p.id = $1
`

	var row partyRow
	if err := r.db.GetContext(ctx, &row, partyQuery, id.Value()); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			recordPartyRepositoryError(span, interactionmodel.ErrPartyNotFound)
			return nil, interactionmodel.ErrPartyNotFound
		}
		recordPartyRepositoryError(span, err)
		return nil, err
	}

	const membersQuery = `
SELECT
	u.id,
	u.name,
	u.avatar_path
FROM users AS u
INNER JOIN party_memberships AS pm
	ON pm.user_id = u.id
WHERE pm.party_id = $1
ORDER BY u.name ASC, u.id ASC
`

	var memberRows []partyMemberRow
	if err := r.db.SelectContext(ctx, &memberRows, membersQuery, id.Value()); err != nil {
		recordPartyRepositoryError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Int("meshica.party_member_count", len(memberRows)))

	users := make([]interactionmodel.User, 0, len(memberRows))
	for _, memberRow := range memberRows {
		user, err := memberRow.toDomain()
		if err != nil {
			recordPartyRepositoryError(span, err)
			return nil, err
		}
		users = append(users, user)
	}

	return row.toDomain(users)
}

func recordPartyRepositoryError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func (r *PostgresPartyRepository) FindActiveByUserID(
	ctx context.Context,
	userID interactionmodel.UserID,
) (*interactionmodel.Party, error) {
	const query = `
SELECT
	p.id,
	p.status,
	CAST(EXTRACT(EPOCH FROM p.created_at) * 1000 AS BIGINT) AS created_at_unix_ms,
	CAST(EXTRACT(EPOCH FROM p.updated_at) * 1000 AS BIGINT) AS updated_at_unix_ms
FROM parties AS p
INNER JOIN party_memberships AS pm
	ON pm.party_id = p.id
WHERE pm.user_id = $1
  AND p.status = 'active'
ORDER BY p.updated_at DESC, p.id DESC
LIMIT 1
`

	var row partyRow
	if err := r.db.GetContext(ctx, &row, query, userID.Value()); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, interactionmodel.ErrPartyNotFound
		}
		return nil, err
	}

	return row.toDomain(nil)
}

func (r *PostgresPartyRepository) Create(context.Context, *interactionmodel.Party) error {
	return errors.New("create party is not implemented")
}

func (r *PostgresPartyRepository) Update(context.Context, *interactionmodel.Party) error {
	return errors.New("update party is not implemented")
}

func (r partyRow) toDomain(users []interactionmodel.User) (*interactionmodel.Party, error) {
	status, err := interactionmodel.NewPartyStatus(r.Status)
	if err != nil {
		return nil, err
	}

	return interactionmodel.NewParty(
		interactionmodel.NewPartyID(r.ID),
		status,
		r.CreatedAtUnixMs,
		r.UpdatedAtUnixMs,
		users,
	)
}

func (r partyMemberRow) toDomain() (interactionmodel.User, error) {
	name, err := interactionmodel.NewUserName(r.Name)
	if err != nil {
		return interactionmodel.User{}, err
	}

	var avatarPath *interactionmodel.AvatarPath
	if r.AvatarPath.Valid {
		value, err := interactionmodel.NewAvatarPath(r.AvatarPath.String)
		if err != nil {
			return interactionmodel.User{}, err
		}
		avatarPath = &value
	}

	return interactionmodel.NewUser(
		interactionmodel.NewUserID(r.ID),
		name,
		avatarPath,
	), nil
}
