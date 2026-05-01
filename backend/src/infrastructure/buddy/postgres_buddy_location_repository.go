package buddy

import (
	"context"
	"database/sql"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	"github.com/jmoiron/sqlx"
)

type PostgresBuddyLocationRepository struct {
	db *sqlx.DB
}

func NewPostgresBuddyLocationRepository(db *sqlx.DB) *PostgresBuddyLocationRepository {
	return &PostgresBuddyLocationRepository{db: db}
}

var _ buddyrepository.BuddyLocationRepository = (*PostgresBuddyLocationRepository)(nil)

func (r *PostgresBuddyLocationRepository) UpdateUserLocation(ctx context.Context, userID buddymodel.UserID, latitude float64, longitude float64) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE users
		SET location = ST_SetSRID(ST_MakePoint($3, $2), 4326)::geography
		WHERE id = $1
	`, userID.Value(), latitude, longitude)
	return err
}

func (r *PostgresBuddyLocationRepository) HasBuddyAndLocation(ctx context.Context, userID buddymodel.UserID) (bool, error) {
	var exists bool
	err := r.db.GetContext(ctx, &exists, `
		SELECT EXISTS (
			SELECT 1
			FROM users u
			INNER JOIN buddy_memberships bm ON bm.user_id = u.id
			WHERE u.id = $1
			  AND u.location IS NOT NULL
		)
	`, userID.Value())
	return exists, err
}

func (r *PostgresBuddyLocationRepository) IsBuddyDistanceSatisfied(ctx context.Context, userID buddymodel.UserID, otherUserID buddymodel.UserID, meters float64) (*bool, error) {
	var within sql.NullBool
	err := r.db.GetContext(ctx, &within, `
		SELECT CASE
			WHEN a.location IS NULL OR b.location IS NULL THEN NULL
			ELSE ST_DWithin(a.location, b.location, $3)
		END
		FROM users AS a
		JOIN users AS b ON b.id = $2
		WHERE a.id = $1
	`, userID.Value(), otherUserID.Value(), meters)
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, nil
		}
		return nil, err
	}
	if !within.Valid {
		return nil, nil
	}
	return &within.Bool, nil
}
