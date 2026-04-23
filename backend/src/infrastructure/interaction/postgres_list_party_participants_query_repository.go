package interaction

import (
	"context"
	"database/sql"

	"github.com/jmoiron/sqlx"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type PostgresListPartyParticipantsQueryRepository struct {
	db *sqlx.DB
}

type listPartyParticipantsRow struct {
	ID         string         `db:"id"`
	Name       string         `db:"name"`
	AvatarPath sql.NullString `db:"avatar_path"`
}

func NewPostgresListPartyParticipantsQueryRepository(db *sqlx.DB) *PostgresListPartyParticipantsQueryRepository {
	return &PostgresListPartyParticipantsQueryRepository{db: db}
}

func (r *PostgresListPartyParticipantsQueryRepository) ListPartyParticipants(
	ctx context.Context,
	partyID interactionmodel.PartyID,
) ([]interactionmodel.User, error) {
	const query = `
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

	var rows []listPartyParticipantsRow
	if err := r.db.SelectContext(ctx, &rows, query, partyID.Value()); err != nil {
		return nil, err
	}

	users := make([]interactionmodel.User, 0, len(rows))
	for _, row := range rows {
		user, err := row.toDomain()
		if err != nil {
			return nil, err
		}
		users = append(users, user)
	}
	return users, nil
}

func (r listPartyParticipantsRow) toDomain() (interactionmodel.User, error) {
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
