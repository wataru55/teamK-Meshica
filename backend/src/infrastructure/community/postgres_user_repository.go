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

var userRepositoryTracer = otel.Tracer("backend/src/infrastructure/community/user_repository")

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

type userTagRow struct {
	TagID string `db:"tag_id"`
}

func NewPostgresUserRepository(db *sqlx.DB) *PostgresUserRepository {
	return &PostgresUserRepository{db: db}
}

func (r *PostgresUserRepository) FindByID(ctx context.Context, id communitymodel.UserID) (*communitymodel.User, error) {
	ctx, span := userRepositoryTracer.Start(ctx, "PostgresUserRepository.FindByID")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
		attribute.String("meshica.user_id", id.Value()),
	)

	const userQuery = `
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
	if err := r.db.GetContext(ctx, &row, userQuery, id.Value()); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return nil, err
	}

	const tagQuery = `
SELECT ut.tag_id AS tag_id
FROM user_tags ut
WHERE ut.user_id = $1
`

	var tagRows []userTagRow
	if err := r.db.SelectContext(ctx, &tagRows, tagQuery, id.Value()); err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return nil, err
	}

	user, err := row.toDomain(tagRows)
	if err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return nil, err
	}
	span.SetAttributes(attribute.String("meshica.organization_id", user.OrganizationID().Value()))

	return user, nil
}

func (r *PostgresUserRepository) Save(ctx context.Context, user *communitymodel.User) error {
	ctx, span := userRepositoryTracer.Start(ctx, "PostgresUserRepository.Save")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "UPDATE"),
		attribute.String("meshica.user_id", user.ID().Value()),
		attribute.String("meshica.organization_id", user.OrganizationID().Value()),
	)

	tx, err := r.db.BeginTxx(ctx, nil)
	if err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return err
	}
	defer func() {
		_ = tx.Rollback()
	}()

	const updateQuery = `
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

	if _, err := tx.ExecContext(
		ctx,
		updateQuery,
		user.ID().Value(),
		user.Name().Value(),
		avatarPath,
		bio,
	); err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return err
	}

	if _, err := tx.ExecContext(
		ctx,
		`DELETE FROM user_tags WHERE user_id = $1`,
		user.ID().Value(),
	); err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return err
	}

	if err := insertUserTags(ctx, tx, user.ID().Value(), user.TagIDs()); err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return err
	}

	if err := tx.Commit(); err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return err
	}
	return nil
}

func insertUserTags(ctx context.Context, tx *sqlx.Tx, userID string, tagIDs []communitymodel.TagID) error {
	for _, tagID := range tagIDs {
		if _, err := tx.ExecContext(
			ctx,
			`INSERT INTO user_tags (user_id, tag_id) VALUES ($1, $2)`,
			userID,
			tagID.Value(),
		); err != nil {
			return err
		}
	}
	return nil
}

func (r userRow) toDomain(tagRows []userTagRow) (*communitymodel.User, error) {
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

	tagIDs := make([]communitymodel.TagID, 0, len(tagRows))
	for _, row := range tagRows {
		id, err := communitymodel.NewTagID(row.TagID)
		if err != nil {
			return nil, err
		}
		tagIDs = append(tagIDs, id)
	}

	return communitymodel.NewUserWithTags(
		userID,
		communitymodel.NewOrganizationID(r.OrganizationID),
		name,
		email,
		avatarPath,
		communitymodel.NewActiveStatus(r.IsActive),
		bio,
		tagIDs,
	), nil
}
