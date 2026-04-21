package matchmaking

import (
	"context"

	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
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

func (r *PostgresMatchWorkerRepository) FindWaitingUserIDs(ctx context.Context) ([]string, error) {
	_ = ctx

	// TODO: match_entry 導入後は waiting entry を正として取得する。
	return []string{}, nil
}

func (r *PostgresMatchWorkerRepository) ApplyMatchResult(ctx context.Context, parties []matchmakingrepository.MatchedParty, unmatchedUserIDs []string) error {
	_ = ctx
	_ = parties
	_ = unmatchedUserIDs

	// TODO: party, party_membership, chat room を transaction で反映する。
	return nil
}
