package admin

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
)

type PostgresUserRepository struct {
	db *sqlx.DB
}

type userRow struct {
	ID                  string `db:"id"`
	OrganizationID      string `db:"organization_id"`
	Name                string `db:"name"`
	Email               string `db:"email"`
	IsActive            bool   `db:"is_active"`
	IsSystemAdmin       bool   `db:"is_system_admin"`
	IsOrganizationAdmin bool   `db:"is_organization_admin"`
}

func NewPostgresUserRepository(db *sqlx.DB) *PostgresUserRepository {
	return &PostgresUserRepository{db: db}
}

func (r *PostgresUserRepository) FindByUserID(
	ctx context.Context,
	userID adminmodel.UserID,
) (*adminmodel.User, error) {
	const query = `
SELECT
	id,
	organization_id,
	name,
	email,
	is_active,
	is_system_admin,
	is_organization_admin
	FROM users
	WHERE id = $1
		`

	return r.getUser(ctx, query, userID.Value())
}

func (r *PostgresUserRepository) FindByUserIDAndOrganizationID(
	ctx context.Context,
	userID adminmodel.UserID,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.User, error) {
	const query = `
SELECT
	id,
	organization_id,
	name,
	email,
	is_active,
	is_system_admin,
	is_organization_admin
	FROM users
	WHERE id = $1
	  AND organization_id = $2
		`

	return r.getUser(ctx, query, userID.Value(), organizationID.Value())
}

func (r *PostgresUserRepository) Update(ctx context.Context, user *adminmodel.User) error {
	const query = `
UPDATE users
SET is_active = $2
WHERE id = $1
	`

	_, err := r.db.ExecContext(
		ctx,
		query,
		user.ID().Value(),
		user.IsActive().Value(),
	)
	return err
}

func (r *PostgresUserRepository) getUser(
	ctx context.Context,
	query string,
	args ...any,
) (*adminmodel.User, error) {
	var row userRow
	if err := r.db.GetContext(ctx, &row, query, args...); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}

	return row.toDomain()
}

func (r userRow) toDomain() (*adminmodel.User, error) {
	userID, err := adminmodel.NewUserID(r.ID)
	if err != nil {
		return nil, err
	}

	name, err := adminmodel.NewUserName(r.Name)
	if err != nil {
		return nil, err
	}

	email, err := adminmodel.NewEmail(r.Email)
	if err != nil {
		return nil, err
	}

	return adminmodel.NewUser(
		userID,
		adminmodel.NewOrganizationID(r.OrganizationID),
		name,
		email,
		adminmodel.NewActiveStatus(r.IsActive),
		adminmodel.NewSystemAdminStatus(r.IsSystemAdmin),
		adminmodel.NewOrganizationAdminStatus(r.IsOrganizationAdmin),
	), nil
}
