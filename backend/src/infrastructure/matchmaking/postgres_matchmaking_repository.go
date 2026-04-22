package matchmaking

import (
	"context"
	"database/sql"
	"fmt"

	matchmakingmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/model"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	"github.com/google/uuid"
	"github.com/jmoiron/sqlx"
	"github.com/lib/pq"
)

type PostgresMatchmakingRepository struct {
	db *sqlx.DB
}

func NewPostgresMatchmakingRepository(db *sqlx.DB) *PostgresMatchmakingRepository {
	return &PostgresMatchmakingRepository{db: db}
}

func (r *PostgresMatchmakingRepository) GetMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID) (matchmakingmodel.MatchMakingStatus, error) {
	var status string
	if err := r.db.GetContext(ctx, &status, `
		SELECT match_making_status
		FROM users
		WHERE id = $1
	`, userID.Value()); err != nil {
		return matchmakingmodel.MatchMakingStatus{}, err
	}

	return matchmakingmodel.NewMatchMakingStatus(status)
}

func (r *PostgresMatchmakingRepository) UpdateMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE users
		SET match_making_status = $2
		WHERE id = $1
	`, userID.Value(), status.Value())
	return err
}

func (r *PostgresMatchmakingRepository) FindActivePartyByUserID(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error) {
	var partyID string
	err := r.db.GetContext(ctx, &partyID, `
		SELECT p.id
		FROM parties p
		INNER JOIN party_memberships pm ON pm.party_id = p.id
		WHERE pm.user_id = $1
		  AND p.status = 'active'
		ORDER BY p.created_at DESC
		LIMIT 1
	`, userID.Value())
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, nil
		}
		return nil, err
	}

	id := matchmakingmodel.NewPartyID(partyID)
	return &id, nil
}

func (r *PostgresMatchmakingRepository) CountWaitingUsers(ctx context.Context) (uint32, error) {
	var count uint32
	if err := r.db.GetContext(ctx, &count, `
		SELECT COUNT(*)
		FROM users
		WHERE is_active = TRUE
		  AND match_making_status = 'waiting'
	`); err != nil {
		return 0, err
	}

	return count, nil
}

func (r *PostgresMatchWorkerRepository) FindWaitingUserIDs(ctx context.Context) ([]string, error) {
	var userIDs []string
	if err := r.db.SelectContext(ctx, &userIDs, `
		SELECT id
		FROM users
		WHERE is_active = TRUE
		  AND match_making_status = 'waiting'
		ORDER BY created_at ASC
	`); err != nil {
		return nil, err
	}
	return userIDs, nil
}

func (r *PostgresMatchWorkerRepository) ApplyMatchResult(ctx context.Context, parties []matchmakingrepository.MatchedParty, unmatchedUserIDs []string) error {
	tx, err := r.db.BeginTxx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()

	activePartyStatus, err := matchmakingmodel.NewPartyStatus(matchmakingmodel.PartyStatusActive)
	if err != nil {
		return err
	}
	matchedStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusMatched)
	if err != nil {
		return err
	}
	waitingStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusWaiting)
	if err != nil {
		return err
	}

	for _, party := range parties {
		domainParty, err := r.buildParty(ctx, party.UserIDs, activePartyStatus)
		if err != nil {
			return err
		}

		if _, err := tx.ExecContext(ctx, `
			INSERT INTO parties (id, status)
			VALUES ($1, 'active')
		`, domainParty.ID().Value()); err != nil {
			return err
		}

		matchedUserIDs := make([]string, 0, len(domainParty.Users()))
		for _, user := range domainParty.Users() {
			if _, err := tx.ExecContext(ctx, `
				INSERT INTO party_memberships (party_id, user_id)
				VALUES ($1, $2)
			`, domainParty.ID().Value(), user.ID().Value()); err != nil {
				return err
			}
			user.ChangeMatchMakingStatus(matchedStatus)
			matchedUserIDs = append(matchedUserIDs, user.ID().Value())
		}

		if _, err := tx.ExecContext(ctx, `
			UPDATE users
			SET match_making_status = $2
			WHERE id = ANY($1)
		`, pq.Array(matchedUserIDs), matchedStatus.Value()); err != nil {
			return err
		}
	}

	if len(unmatchedUserIDs) > 0 {
		if _, err := tx.ExecContext(ctx, `
			UPDATE users
			SET match_making_status = $2
			WHERE id = ANY($1)
		`, pq.Array(unmatchedUserIDs), waitingStatus.Value()); err != nil {
			return err
		}
	}

	return tx.Commit()
}

func (r *PostgresMatchWorkerRepository) buildParty(
	ctx context.Context,
	userIDs []string,
	status matchmakingmodel.PartyStatus,
) (*matchmakingmodel.Party, error) {
	users, err := r.findUsersByIDs(ctx, userIDs)
	if err != nil {
		return nil, err
	}

	party := matchmakingmodel.NewParty(matchmakingmodel.NewPartyID(uuid.NewString()), status)
	for _, userID := range userIDs {
		user, ok := users[userID]
		if !ok {
			return nil, fmt.Errorf("user not found for matched party: %s", userID)
		}

		if err := party.AddUser(user); err != nil {
			return nil, err
		}
	}

	return party, nil
}

func (r *PostgresMatchWorkerRepository) findUsersByIDs(ctx context.Context, userIDs []string) (map[string]matchmakingmodel.User, error) {
	type userRow struct {
		ID                string `db:"id"`
		OrganizationID    string `db:"organization_id"`
		MatchMakingStatus string `db:"match_making_status"`
		IsActive          bool   `db:"is_active"`
	}

	rows := []userRow{}
	if err := r.db.SelectContext(ctx, &rows, `
		SELECT id, organization_id, match_making_status, is_active
		FROM users
		WHERE id = ANY($1)
	`, pq.Array(userIDs)); err != nil {
		return nil, err
	}

	users := make(map[string]matchmakingmodel.User, len(rows))
	for _, row := range rows {
		status, err := matchmakingmodel.NewMatchMakingStatus(row.MatchMakingStatus)
		if err != nil {
			return nil, err
		}

		user := matchmakingmodel.NewUser(
			matchmakingmodel.NewUserID(row.ID),
			matchmakingmodel.NewOrganizationID(row.OrganizationID),
			status,
			row.IsActive,
		)
		users[row.ID] = user
	}

	return users, nil
}
