package community

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type PostgresUserRepository struct {
	db *sqlx.DB
}

type userRow struct {
	ID             string         `db:"id"`
	OrganizationID string         `db:"organization_id"`
	Name           string         `db:"name"`
	Email          string         `db:"email"`
	AvatarPath     sql.NullString `db:"avatar_path"`
	IsActive       bool           `db:"is_active"`
	Bio            sql.NullString `db:"bio"`
}

func NewPostgresUserRepository(db *sqlx.DB) *PostgresUserRepository {
	return &PostgresUserRepository{db: db}
}

func (r *PostgresUserRepository) FindByID(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
	const query = `
SELECT
	id,
	organization_id,
	name,
	email,
	avatar_path,
	is_active,
	bio
FROM users
WHERE id = $1
`

	var row userRow
	if err := r.db.GetContext(ctx, &row, query, id.Value()); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}

	return row.toDomain()
}

func (r *PostgresUserRepository) Save(ctx context.Context, user *communitymodel.User) error {
	const query = `
UPDATE users
SET
	name = $2,
	avatar_path = $3,
	bio = $4
WHERE id = $1
`

	var avatarPath any
	if user.AvatarPath() != nil {
		avatarPath = user.AvatarPath().Value()
	}

	var bio any
	if user.Bio() != nil {
		bio = user.Bio().Value()
	}

	_, err := r.db.ExecContext(
		ctx,
		query,
		user.ID().Value(),
		user.Name().Value(),
		avatarPath,
		bio,
	)
	return err
}

func (r userRow) toDomain() (*communitymodel.User, error) {
	userID, err := communitymodel.NewUserID(r.ID)
	if err != nil {
		return nil, err
	}

	name, err := communitymodel.NewUserName(r.Name)
	if err != nil {
		return nil, err
	}

	email, err := communitymodel.NewEmail(r.Email)
	if err != nil {
		return nil, err
	}

	var avatarPath *communitymodel.AvatarPath
	if r.AvatarPath.Valid {
		value, err := communitymodel.NewAvatarPath(r.AvatarPath.String)
		if err != nil {
			return nil, err
		}
		avatarPath = &value
	}

	var bio *communitymodel.UserBio
	if r.Bio.Valid {
		value, err := communitymodel.NewUserBio(r.Bio.String)
		if err != nil {
			return nil, err
		}
		bio = &value
	}

	return communitymodel.NewUser(
		userID,
		communitymodel.NewOrganizationID(r.OrganizationID),
		name,
		email,
		avatarPath,
		communitymodel.NewActiveStatus(r.IsActive),
		bio,
	), nil
}
