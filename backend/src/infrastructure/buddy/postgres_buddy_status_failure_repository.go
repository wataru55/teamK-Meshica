package buddy

import (
	"context"
	"database/sql"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	"github.com/jmoiron/sqlx"
)

type PostgresBuddyStatusFailureRepository struct {
	db *sqlx.DB
}

func NewPostgresBuddyStatusFailureRepository(db *sqlx.DB) *PostgresBuddyStatusFailureRepository {
	return &PostgresBuddyStatusFailureRepository{db: db}
}

var _ buddyrepository.BuddyStatusFailureRepository = (*PostgresBuddyStatusFailureRepository)(nil)

func (r *PostgresBuddyStatusFailureRepository) Upsert(ctx context.Context, failure *buddymodel.BuddyStatusFailure) error {
	var relatedUserID *string
	if failure.RelatedUserID() != nil {
		value := failure.RelatedUserID().Value()
		relatedUserID = &value
	}
	_, err := r.db.ExecContext(ctx, `
		INSERT INTO buddy_status_failures (user_id, status, related_user_id)
		VALUES ($1, 'failed', $2)
		ON CONFLICT (user_id) DO UPDATE
		SET status = 'failed',
		    related_user_id = EXCLUDED.related_user_id
	`, failure.UserID().Value(), relatedUserID)
	return err
}

func (r *PostgresBuddyStatusFailureRepository) FindByUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.BuddyStatusFailure, error) {
	var row buddyStatusFailureRow
	err := r.db.GetContext(ctx, &row, `
		SELECT user_id, related_user_id
		FROM buddy_status_failures
		WHERE user_id = $1
		  AND status = 'failed'
	`, userID.Value())
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, nil
		}
		return nil, err
	}
	return row.toDomain(), nil
}

func (r *PostgresBuddyStatusFailureRepository) ClearByUserID(ctx context.Context, userID buddymodel.UserID) error {
	_, err := r.db.ExecContext(ctx, `
		DELETE FROM buddy_status_failures
		WHERE user_id = $1
	`, userID.Value())
	return err
}

type buddyStatusFailureRow struct {
	UserID        string         `db:"user_id"`
	RelatedUserID sql.NullString `db:"related_user_id"`
}

func (r buddyStatusFailureRow) toDomain() *buddymodel.BuddyStatusFailure {
	var relatedUserID *buddymodel.UserID
	if r.RelatedUserID.Valid {
		value := buddymodel.NewUserID(r.RelatedUserID.String)
		relatedUserID = &value
	}
	return buddymodel.NewBuddyStatusFailure(
		buddymodel.NewUserID(r.UserID),
		relatedUserID,
	)
}
