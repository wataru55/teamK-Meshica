package matchmaking

import (
	"context"

	"github.com/jmoiron/sqlx"
)

type PostgresMatchWorkerRepository struct {
	db *sqlx.DB
}

func NewPostgresMatchWorkerRepository(db *sqlx.DB) *PostgresMatchWorkerRepository {
	return &PostgresMatchWorkerRepository{db: db}
}

func (r *PostgresMatchWorkerRepository) TryAdvisoryLock(ctx context.Context, lockKey int64) (bool, error) {
	var locked bool
	if err := r.db.GetContext(ctx, &locked, "SELECT pg_try_advisory_lock($1)", lockKey); err != nil {
		return false, err
	}
	return locked, nil
}

func (r *PostgresMatchWorkerRepository) ReleaseAdvisoryLock(ctx context.Context, lockKey int64) error {
	var released bool
	return r.db.GetContext(ctx, &released, "SELECT pg_advisory_unlock($1)", lockKey)
}
