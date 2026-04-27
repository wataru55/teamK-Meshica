package community

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

type SyncIdentityRepository struct {
	db *sqlx.DB
}

func NewSyncIdentityRepository(db *sqlx.DB) *SyncIdentityRepository {
	return &SyncIdentityRepository{db: db}
}

func (r *SyncIdentityRepository) FindByAuthID(ctx context.Context, authID string) (*usecase.SyncIdentityUserRecord, error) {
	const query = `
SELECT id
FROM users
WHERE auth_id = $1
`

	var userID string
	if err := r.db.GetContext(ctx, &userID, query, authID); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}

	return &usecase.SyncIdentityUserRecord{UserID: userID}, nil
}

func (r *SyncIdentityRepository) Create(ctx context.Context, params usecase.SyncIdentityCreateUserParams) (*usecase.SyncIdentityUserRecord, error) {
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
		return nil, err
	}

	return &usecase.SyncIdentityUserRecord{UserID: params.UserID}, nil
}

func (r *SyncIdentityRepository) ResolveByEmailDomain(ctx context.Context, email string) (string, error) {
	const query = `
SELECT id
FROM organizations
WHERE domain = split_part($1, '@', 2)
`

	var organizationID string
	if err := r.db.GetContext(ctx, &organizationID, query, email); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return "", nil
		}
		return "", err
	}

	return organizationID, nil
}
