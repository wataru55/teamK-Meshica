package buddy

import (
	"context"
	"database/sql"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	"github.com/jmoiron/sqlx"
)

type PostgresBuddyInviteRepository struct {
	db *sqlx.DB
}

func NewPostgresBuddyInviteRepository(db *sqlx.DB) *PostgresBuddyInviteRepository {
	return &PostgresBuddyInviteRepository{db: db}
}

var _ buddyrepository.BuddyInviteRepository = (*PostgresBuddyInviteRepository)(nil)

func (r *PostgresBuddyInviteRepository) FindByCode(ctx context.Context, code string) (*buddymodel.BuddyInvite, error) {
	var row buddyInviteRow
	err := r.db.GetContext(ctx, &row, `
		SELECT id, code, owner_user_id, expires_at, consumed_at
		FROM buddy_invites
		WHERE code = $1
		ORDER BY created_at DESC
		LIMIT 1
	`, code)
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, nil
		}
		return nil, err
	}

	return row.toDomain(), nil
}

func (r *PostgresBuddyInviteRepository) FindReusableByOwnerUserID(ctx context.Context, userID buddymodel.UserID) (*buddymodel.BuddyInvite, error) {
	var row buddyInviteRow
	err := r.db.GetContext(ctx, &row, `
		SELECT id, code, owner_user_id, expires_at, consumed_at
		FROM buddy_invites
		WHERE owner_user_id = $1
		  AND consumed_at IS NULL
		  AND expires_at > CURRENT_TIMESTAMP
		ORDER BY created_at DESC
		LIMIT 1
	`, userID.Value())
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, nil
		}
		return nil, err
	}

	return row.toDomain(), nil
}

func (r *PostgresBuddyInviteRepository) Create(ctx context.Context, invite *buddymodel.BuddyInvite) error {
	_, err := r.db.ExecContext(ctx, `
		INSERT INTO buddy_invites (id, code, owner_user_id, expires_at, consumed_at)
		VALUES ($1, $2, $3, $4, $5)
	`, invite.ID().Value(), invite.Code(), invite.OwnerUserID().Value(), invite.ExpiresAt(), invite.ConsumedAt())
	return err
}

func (r *PostgresBuddyInviteRepository) Consume(ctx context.Context, inviteID buddymodel.BuddyInviteID) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE buddy_invites
		SET consumed_at = CURRENT_TIMESTAMP
		WHERE id = $1
		  AND consumed_at IS NULL
	`, inviteID.Value())
	return err
}

type buddyInviteRow struct {
	ID          string       `db:"id"`
	Code        string       `db:"code"`
	OwnerUserID string       `db:"owner_user_id"`
	ExpiresAt   time.Time    `db:"expires_at"`
	ConsumedAt  sql.NullTime `db:"consumed_at"`
}

func (r buddyInviteRow) toDomain() *buddymodel.BuddyInvite {
	var consumedAt *time.Time
	if r.ConsumedAt.Valid {
		consumedAt = &r.ConsumedAt.Time
	}
	return buddymodel.NewBuddyInvite(
		buddymodel.NewBuddyInviteID(r.ID),
		r.Code,
		buddymodel.NewUserID(r.OwnerUserID),
		r.ExpiresAt,
		consumedAt,
	)
}
