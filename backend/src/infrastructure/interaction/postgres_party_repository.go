package interaction

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type PostgresPartyRepository struct {
	db *sqlx.DB
}

type partyRow struct {
	ID              string `db:"id"`
	Status          string `db:"status"`
	CreatedAtUnixMs int64  `db:"created_at_unix_ms"`
	UpdatedAtUnixMs int64  `db:"updated_at_unix_ms"`
}

func NewPostgresPartyRepository(db *sqlx.DB) *PostgresPartyRepository {
	return &PostgresPartyRepository{db: db}
}

func (r *PostgresPartyRepository) FindByID(
	ctx context.Context,
	id interactionmodel.PartyID,
) (*interactionmodel.Party, error) {
	const query = `
SELECT
	p.id,
	p.status,
	CAST(EXTRACT(EPOCH FROM p.created_at) * 1000 AS BIGINT) AS created_at_unix_ms,
	CAST(EXTRACT(EPOCH FROM p.updated_at) * 1000 AS BIGINT) AS updated_at_unix_ms
FROM parties AS p
WHERE p.id = $1
`

	var row partyRow
	if err := r.db.GetContext(ctx, &row, query, id.Value()); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, interactionmodel.ErrPartyNotFound
		}
		return nil, err
	}

	return row.toDomain()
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

	return row.toDomain()
}

func (r *PostgresPartyRepository) HasUser(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	userID interactionmodel.UserID,
) (bool, error) {
	const query = `
SELECT EXISTS (
	SELECT 1
	FROM party_memberships
	WHERE party_id = $1
	  AND user_id = $2
)
`

	var exists bool
	if err := r.db.GetContext(ctx, &exists, query, partyID.Value(), userID.Value()); err != nil {
		return false, err
	}
	return exists, nil
}

func (r *PostgresPartyRepository) Create(context.Context, *interactionmodel.Party) error {
	return errors.New("create party is not implemented")
}

func (r *PostgresPartyRepository) Update(context.Context, *interactionmodel.Party) error {
	return errors.New("update party is not implemented")
}

func (r partyRow) toDomain() (*interactionmodel.Party, error) {
	status, err := interactionmodel.NewPartyStatus(r.Status)
	if err != nil {
		return nil, err
	}

	return interactionmodel.NewParty(
		interactionmodel.NewPartyID(r.ID),
		status,
		r.CreatedAtUnixMs,
		r.UpdatedAtUnixMs,
		nil,
	)
}
