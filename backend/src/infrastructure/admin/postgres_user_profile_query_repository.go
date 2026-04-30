package admin

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	adminmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/admin/model"
)

type PostgresUserProfileQueryRepository struct {
	db *sqlx.DB
}

type userProfileRow struct {
	UserID              string `db:"user_id"`
	OrganizationID      string `db:"organization_id"`
	UserName            string `db:"user_name"`
	Email               string `db:"email"`
	IsActive            bool   `db:"is_active"`
	IsSystemAdmin       bool   `db:"is_system_admin"`
	IsOrganizationAdmin bool   `db:"is_organization_admin"`
	OrganizationName    string `db:"organization_name"`
}

func NewPostgresUserProfileQueryRepository(db *sqlx.DB) *PostgresUserProfileQueryRepository {
	return &PostgresUserProfileQueryRepository{db: db}
}

func (r *PostgresUserProfileQueryRepository) List(ctx context.Context) ([]*adminmodel.UserProfile, error) {
	const query = userProfileSelectQuery + `
ORDER BY u.created_at ASC, u.id ASC
	`

	return r.selectUserProfiles(ctx, query)
}

func (r *PostgresUserProfileQueryRepository) ListByOrganizationID(
	ctx context.Context,
	organizationID adminmodel.OrganizationID,
) ([]*adminmodel.UserProfile, error) {
	const query = userProfileSelectQuery + `
WHERE u.organization_id = $1
ORDER BY u.created_at ASC, u.id ASC
	`

	return r.selectUserProfiles(ctx, query, organizationID.Value())
}

func (r *PostgresUserProfileQueryRepository) FindByUserID(
	ctx context.Context,
	userID adminmodel.UserID,
) (*adminmodel.UserProfile, error) {
	const query = userProfileSelectQuery + `
WHERE u.id = $1
	`

	return r.getUserProfile(ctx, query, userID.Value())
}

func (r *PostgresUserProfileQueryRepository) FindByUserIDAndOrganizationID(
	ctx context.Context,
	userID adminmodel.UserID,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.UserProfile, error) {
	const query = userProfileSelectQuery + `
WHERE u.id = $1
  AND u.organization_id = $2
	`

	return r.getUserProfile(ctx, query, userID.Value(), organizationID.Value())
}

func (r *PostgresUserProfileQueryRepository) FindByEmail(
	ctx context.Context,
	email adminmodel.Email,
) (*adminmodel.UserProfile, error) {
	const query = userProfileSelectQuery + `
WHERE u.email = $1
	`

	return r.getUserProfile(ctx, query, email.Value())
}

func (r *PostgresUserProfileQueryRepository) FindByEmailAndOrganizationID(
	ctx context.Context,
	email adminmodel.Email,
	organizationID adminmodel.OrganizationID,
) (*adminmodel.UserProfile, error) {
	const query = userProfileSelectQuery + `
WHERE u.email = $1
  AND u.organization_id = $2
	`

	return r.getUserProfile(ctx, query, email.Value(), organizationID.Value())
}

func (r *PostgresUserProfileQueryRepository) SearchByName(
	ctx context.Context,
	name adminmodel.UserName,
) ([]*adminmodel.UserProfile, error) {
	const query = userProfileSelectQuery + `
WHERE u.name = $1
ORDER BY u.created_at ASC, u.id ASC
	`

	return r.selectUserProfiles(ctx, query, name.Value())
}

func (r *PostgresUserProfileQueryRepository) SearchByNameAndOrganizationID(
	ctx context.Context,
	name adminmodel.UserName,
	organizationID adminmodel.OrganizationID,
) ([]*adminmodel.UserProfile, error) {
	const query = userProfileSelectQuery + `
WHERE u.name = $1
  AND u.organization_id = $2
ORDER BY u.created_at ASC, u.id ASC
	`

	return r.selectUserProfiles(ctx, query, name.Value(), organizationID.Value())
}

const userProfileSelectQuery = `
SELECT
	u.id AS user_id,
	u.organization_id AS organization_id,
	u.name AS user_name,
	u.email AS email,
	u.is_active AS is_active,
	u.is_system_admin AS is_system_admin,
	u.is_organization_admin AS is_organization_admin,
	o.name AS organization_name
FROM users AS u
INNER JOIN organizations AS o ON o.id = u.organization_id
`

func (r *PostgresUserProfileQueryRepository) selectUserProfiles(
	ctx context.Context,
	query string,
	args ...any,
) ([]*adminmodel.UserProfile, error) {
	var rows []userProfileRow
	if err := r.db.SelectContext(ctx, &rows, query, args...); err != nil {
		return nil, err
	}

	userProfiles := make([]*adminmodel.UserProfile, 0, len(rows))
	for _, row := range rows {
		userProfile, err := row.toDomain()
		if err != nil {
			return nil, err
		}
		userProfiles = append(userProfiles, userProfile)
	}

	return userProfiles, nil
}

func (r *PostgresUserProfileQueryRepository) getUserProfile(
	ctx context.Context,
	query string,
	args ...any,
) (*adminmodel.UserProfile, error) {
	var row userProfileRow
	if err := r.db.GetContext(ctx, &row, query, args...); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}

	return row.toDomain()
}

func (r userProfileRow) toDomain() (*adminmodel.UserProfile, error) {
	userID, err := adminmodel.NewUserID(r.UserID)
	if err != nil {
		return nil, err
	}

	userName, err := adminmodel.NewUserName(r.UserName)
	if err != nil {
		return nil, err
	}

	email, err := adminmodel.NewEmail(r.Email)
	if err != nil {
		return nil, err
	}

	organizationName, err := adminmodel.NewOrganizationName(r.OrganizationName)
	if err != nil {
		return nil, err
	}

	organizationID := adminmodel.NewOrganizationID(r.OrganizationID)

	return &adminmodel.UserProfile{
		User: adminmodel.NewUser(
			userID,
			organizationID,
			userName,
			email,
			adminmodel.NewActiveStatus(r.IsActive),
			adminmodel.NewSystemAdminStatus(r.IsSystemAdmin),
			adminmodel.NewOrganizationAdminStatus(r.IsOrganizationAdmin),
		),
		Organization: adminmodel.NewOrganization(
			organizationID,
			organizationName,
		),
	}, nil
}
