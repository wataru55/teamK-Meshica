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

var userProfileQueryRepositoryTracer = otel.Tracer("backend/src/infrastructure/community/user_profile_query_repository")

type PostgresUserProfileQueryRepository struct {
	db *sqlx.DB
}

type userProfileRow struct {
	UserID           string         `db:"user_id"`
	OrganizationID   string         `db:"organization_id"`
	UserName         string         `db:"user_name"`
	Email            string         `db:"email"`
	AvatarPath       sql.NullString `db:"avatar_path"`
	IsActive         bool           `db:"is_active"`
	Bio              sql.NullString `db:"bio"`
	OrganizationName string         `db:"organization_name"`
}

func NewPostgresUserProfileQueryRepository(db *sqlx.DB) *PostgresUserProfileQueryRepository {
	return &PostgresUserProfileQueryRepository{db: db}
}

func (r *PostgresUserProfileQueryRepository) FindByUserID(ctx context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error) {
	ctx, span := userProfileQueryRepositoryTracer.Start(ctx, "PostgresUserProfileQueryRepository.FindByUserID")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
		attribute.String("meshica.user_id", userID.Value()),
	)

	const query = `
SELECT
	u.id AS user_id,
	u.organization_id AS organization_id,
	u.name AS user_name,
	u.email AS email,
	u.avatar_path AS avatar_path,
	u.is_active AS is_active,
	u.bio AS bio,
	o.name AS organization_name
FROM users AS u
INNER JOIN organizations AS o ON o.id = u.organization_id
WHERE u.id = $1
`

	var row userProfileRow
	if err := r.db.GetContext(ctx, &row, query, userID.Value()); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			span.RecordError(communitymodel.ErrUserProfileNotFound)
			span.SetStatus(codes.Error, communitymodel.ErrUserProfileNotFound.Error())
			return nil, communitymodel.ErrUserProfileNotFound
		}
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return nil, err
	}

	profile, err := row.toDomain()
	if err != nil {
		span.RecordError(err)
		span.SetStatus(codes.Error, err.Error())
		return nil, err
	}
	span.SetAttributes(attribute.String("meshica.organization_id", profile.User.OrganizationID().Value()))

	return profile, nil
}

func (r userProfileRow) toDomain() (*communitymodel.UserProfile, error) {
	userID, err := communitymodel.NewUserID(r.UserID)
	if err != nil {
		return nil, err
	}

	userName, err := communitymodel.NewUserName(r.UserName)
	if err != nil {
		return nil, err
	}

	email, err := communitymodel.NewEmail(r.Email)
	if err != nil {
		return nil, err
	}

	organizationName, err := communitymodel.NewOrganizationName(r.OrganizationName)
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

	return &communitymodel.UserProfile{
		User: communitymodel.NewUser(
			userID,
			communitymodel.NewOrganizationID(r.OrganizationID),
			userName,
			email,
			avatarPath,
			communitymodel.NewActiveStatus(r.IsActive),
			bio,
		),
		Organization: communitymodel.NewOrganization(
			communitymodel.NewOrganizationID(r.OrganizationID),
			organizationName,
		),
	}, nil
}
