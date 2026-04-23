package buddy

import (
	"context"
	"database/sql"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	"github.com/jmoiron/sqlx"
)

type PostgresBuddyRepository struct {
	db *sqlx.DB
}

func NewPostgresBuddyRepository(db *sqlx.DB) *PostgresBuddyRepository {
	return &PostgresBuddyRepository{db: db}
}

var _ buddyrepository.BuddyRepository = (*PostgresBuddyRepository)(nil)

func (r *PostgresBuddyRepository) FindByID(ctx context.Context, id buddymodel.BuddyID) (*buddymodel.Buddy, error) {
	return r.findOne(ctx, `
		SELECT buddy_id, user_id
		FROM buddy_memberships
		WHERE buddy_id = $1
		ORDER BY user_id ASC
	`, id.Value())
}

func (r *PostgresBuddyRepository) FindByUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.Buddy, error) {
	var buddyID string
	err := r.db.GetContext(ctx, &buddyID, `
		SELECT buddy_id
		FROM buddy_memberships
		WHERE user_id = $1
		LIMIT 1
	`, userID.Value())
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, nil
		}
		return nil, err
	}

	return r.FindByID(ctx, buddymodel.NewBuddyID(buddyID))
}

func (r *PostgresBuddyRepository) Create(ctx context.Context, buddy *buddymodel.Buddy) error {
	tx, err := r.db.BeginTxx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()

	if _, err := tx.ExecContext(ctx, `
		INSERT INTO buddies (id)
		VALUES ($1)
	`, buddy.ID().Value()); err != nil {
		return err
	}

	for _, userID := range buddy.UserIDs() {
		if _, err := tx.ExecContext(ctx, `
			INSERT INTO buddy_memberships (buddy_id, user_id)
			VALUES ($1, $2)
		`, buddy.ID().Value(), userID.Value()); err != nil {
			return err
		}
	}

	return tx.Commit()
}

func (r *PostgresBuddyRepository) Delete(ctx context.Context, id buddymodel.BuddyID) error {
	_, err := r.db.ExecContext(ctx, `
		DELETE FROM buddies
		WHERE id = $1
	`, id.Value())
	return err
}

type buddyMembershipRow struct {
	BuddyID string `db:"buddy_id"`
	UserID  string `db:"user_id"`
}

func (r *PostgresBuddyRepository) findOne(ctx context.Context, query string, arg string) (*buddymodel.Buddy, error) {
	var rows []buddyMembershipRow
	if err := r.db.SelectContext(ctx, &rows, query, arg); err != nil {
		return nil, err
	}
	if len(rows) == 0 {
		return nil, nil
	}

	userIDs := make([]buddymodel.UserID, 0, len(rows))
	for _, row := range rows {
		userIDs = append(userIDs, buddymodel.NewUserID(row.UserID))
	}

	return buddymodel.NewBuddy(buddymodel.NewBuddyID(rows[0].BuddyID), userIDs)
}
