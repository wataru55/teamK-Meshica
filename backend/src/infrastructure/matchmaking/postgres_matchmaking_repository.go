package matchmaking

import (
	"context"
	"database/sql"
	"fmt"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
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

func (r *PostgresMatchmakingRepository) GetMyMatchmakingStatusSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
) (*matchmakingrepository.MyMatchmakingStatusSnapshot, error) {
	type statusSnapshotRow struct {
		MatchMakingStatus string         `db:"match_making_status"`
		BuddyFailed       bool           `db:"buddy_failed"`
		BuddyID           sql.NullString `db:"buddy_id"`
		BuddyUserID       sql.NullString `db:"buddy_user_id"`
	}

	var row statusSnapshotRow
	if err := r.db.GetContext(ctx, &row, `
		SELECT
			u.match_making_status,
			bsf.user_id IS NOT NULL AS buddy_failed,
			bm.buddy_id,
			peer.user_id AS buddy_user_id
		FROM users u
		LEFT JOIN buddy_status_failures bsf
			ON bsf.user_id = u.id
			AND bsf.status = 'failed'
		LEFT JOIN buddy_memberships bm
			ON bm.user_id = u.id
		LEFT JOIN buddy_memberships peer
			ON peer.buddy_id = bm.buddy_id
			AND peer.user_id <> u.id
		WHERE u.id = $1
		LIMIT 1
	`, userID.Value()); err != nil {
		return nil, err
	}

	status, err := matchmakingmodel.NewMatchMakingStatus(row.MatchMakingStatus)
	if err != nil {
		return nil, err
	}

	var buddyID *buddymodel.BuddyID
	if row.BuddyID.Valid {
		value := buddymodel.NewBuddyID(row.BuddyID.String)
		buddyID = &value
	}

	var buddyUserID *buddymodel.UserID
	if row.BuddyUserID.Valid {
		value := buddymodel.NewUserID(row.BuddyUserID.String)
		buddyUserID = &value
	}

	return &matchmakingrepository.MyMatchmakingStatusSnapshot{
		MatchMakingStatus: status,
		BuddyFailed:       row.BuddyFailed,
		BuddyID:           buddyID,
		BuddyUserID:       buddyUserID,
	}, nil
}

func (r *PostgresMatchmakingRepository) UpdateMatchMakingStatusByUserID(ctx context.Context, userID matchmakingmodel.UserID, status matchmakingmodel.MatchMakingStatus) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE users
		SET match_making_status = $2
		WHERE id = $1
	`, userID.Value(), status.Value())
	return err
}

func (r *PostgresMatchmakingRepository) StartWaitingWithBuddyByUserID(ctx context.Context, userID matchmakingmodel.UserID) error {
	tx, err := r.db.BeginTxx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()

	var buddyID sql.NullString
	if err := tx.GetContext(ctx, &buddyID, `
		SELECT buddy_id
		FROM buddy_memberships
		WHERE user_id = $1
		LIMIT 1
	`, userID.Value()); err != nil && err != sql.ErrNoRows {
		return err
	}

	waitingStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusWaiting)
	if err != nil {
		return err
	}

	// バディなし: リクエストしたユーザー1人だけがマッチングに参加する。
	if !buddyID.Valid {
		if _, err := tx.ExecContext(ctx, `
			UPDATE users
			SET match_making_status = $2
			WHERE id = $1
			  AND match_making_status IN ('none', 'waiting')
		`, userID.Value(), waitingStatus.Value()); err != nil {
			return err
		}
		return tx.Commit()
	}

	// バディあり: 同じバディに所属する2人が一緒にマッチングに参加する。
	var userIDs []string
	if err := tx.SelectContext(ctx, &userIDs, `
		SELECT user_id
		FROM buddy_memberships
		WHERE buddy_id = $1
		ORDER BY user_id ASC
		FOR UPDATE
	`, buddyID.String); err != nil {
		return err
	}
	if len(userIDs) == 0 {
		return tx.Commit()
	}

	if _, err := tx.ExecContext(ctx, `
		UPDATE users
		SET match_making_status = $2
		WHERE id = ANY($1)
		  AND match_making_status IN ('none', 'waiting')
	`, pq.Array(userIDs), waitingStatus.Value()); err != nil {
		return err
	}

	return tx.Commit()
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

func (r *PostgresMatchmakingRepository) FindActivePartyByUserIDSince(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (*matchmakingmodel.PartyID, error) {
	var partyID string
	err := r.db.GetContext(ctx, &partyID, `
		SELECT p.id
		FROM parties p
		INNER JOIN party_memberships pm ON pm.party_id = p.id
		WHERE pm.user_id = $1
		  AND p.status = 'active'
		  AND p.created_at >= $2
		ORDER BY p.created_at DESC, p.id DESC
		LIMIT 1
	`, userID.Value(), since)
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, nil
		}
		return nil, err
	}

	id := matchmakingmodel.NewPartyID(partyID)
	return &id, nil
}

func (r *PostgresMatchmakingRepository) GetStartMatchmakingV2WatchSnapshot(
	ctx context.Context,
	userID matchmakingmodel.UserID,
	since time.Time,
) (matchmakingrepository.StartMatchmakingV2WatchSnapshot, error) {
	type watchSnapshotRow struct {
		MatchMakingStatus string         `db:"match_making_status"`
		PartyID           sql.NullString `db:"party_id"`
		PartyCreatedAt    sql.NullTime   `db:"party_created_at"`
	}

	var row watchSnapshotRow
	if err := r.db.GetContext(ctx, &row, `
		SELECT
			u.match_making_status,
			active_party.id AS party_id,
			active_party.created_at AS party_created_at
		FROM users u
		LEFT JOIN LATERAL (
			SELECT p.id, p.created_at
			FROM party_memberships pm
			INNER JOIN parties p ON p.id = pm.party_id
			WHERE pm.user_id = u.id
			  AND p.status = 'active'
			  AND p.created_at >= $2
			ORDER BY p.created_at DESC, p.id DESC
			LIMIT 1
		) active_party ON TRUE
		WHERE u.id = $1
	`, userID.Value(), since); err != nil {
		return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, err
	}

	status, err := matchmakingmodel.NewMatchMakingStatus(row.MatchMakingStatus)
	if err != nil {
		return matchmakingrepository.StartMatchmakingV2WatchSnapshot{}, err
	}

	var partyID *matchmakingmodel.PartyID
	if row.PartyID.Valid {
		value := matchmakingmodel.NewPartyID(row.PartyID.String)
		partyID = &value
	}

	var partyCreatedAt *time.Time
	if row.PartyCreatedAt.Valid {
		value := row.PartyCreatedAt.Time
		partyCreatedAt = &value
	}

	return matchmakingrepository.StartMatchmakingV2WatchSnapshot{
		PartyID:           partyID,
		PartyCreatedAt:    partyCreatedAt,
		MatchMakingStatus: status,
	}, nil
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

func (r *PostgresMatchmakingRepository) FindBuddyPeerUserIDsByUserIDs(
	ctx context.Context,
	userIDs []string,
) ([]string, error) {
	if len(userIDs) == 0 {
		return nil, nil
	}

	peerUserIDs := []string{}
	if err := r.db.SelectContext(ctx, &peerUserIDs, `
		SELECT DISTINCT peer.user_id
		FROM buddy_memberships bm
		INNER JOIN buddy_memberships peer
			ON peer.buddy_id = bm.buddy_id
			AND peer.user_id <> bm.user_id
		WHERE bm.user_id = ANY($1)
		ORDER BY peer.user_id ASC
	`, pq.Array(userIDs)); err != nil {
		return nil, err
	}
	return peerUserIDs, nil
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

func (r *PostgresMatchWorkerRepository) FindWaitingCandidates(ctx context.Context) ([]matchmakingrepository.OrganizationWaitingCandidates, error) {
	type waitingUserRow struct {
		OrganizationID string         `db:"organization_id"`
		UserID         string         `db:"user_id"`
		BuddyID        sql.NullString `db:"buddy_id"`
	}

	rows := []waitingUserRow{}
	if err := r.db.SelectContext(ctx, &rows, `
		SELECT
			u.organization_id,
			u.id AS user_id,
			bm.buddy_id
		FROM users u
		LEFT JOIN buddy_memberships bm ON u.id = bm.user_id
		WHERE u.is_active = TRUE
		  AND u.match_making_status = 'waiting'
		ORDER BY u.created_at ASC
	`); err != nil {
		return nil, err
	}

	candidateRows := make([]matchmakingmodel.OrganizationWaitingUserCandidate, 0, len(rows))
	for _, row := range rows {
		if !row.BuddyID.Valid {
			candidateRows = append(candidateRows, matchmakingmodel.NewOrganizationWaitingSingleUserCandidate(
				row.OrganizationID,
				row.UserID,
			))
			continue
		}

		candidateRows = append(candidateRows, matchmakingmodel.NewOrganizationWaitingBuddyUserCandidate(
			row.OrganizationID,
			row.UserID,
			row.BuddyID.String,
		))
	}

	return matchmakingmodel.NewOrganizationWaitingCandidates(candidateRows), nil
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
	noneStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusNone)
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
			matchedUserIDs = append(matchedUserIDs, user.ID().Value())
		}

		if _, err := tx.ExecContext(ctx, `
			UPDATE users
			SET match_making_status = $2
			WHERE id = ANY($1)
		`, pq.Array(matchedUserIDs), noneStatus.Value()); err != nil {
			return err
		}

		if err := r.clearMatchedBuddyState(ctx, tx, matchedUserIDs); err != nil {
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

func (r *PostgresMatchWorkerRepository) clearMatchedBuddyState(
	ctx context.Context,
	tx *sqlx.Tx,
	matchedUserIDs []string,
) error {
	if len(matchedUserIDs) == 0 {
		return nil
	}

	affectedUserIDs, err := r.findMatchedBuddyStateUserIDs(ctx, tx, matchedUserIDs)
	if err != nil {
		return err
	}

	if _, err := tx.ExecContext(ctx, `
		DELETE FROM buddies b
		WHERE EXISTS (
			SELECT 1
			FROM buddy_memberships bm
			WHERE bm.buddy_id = b.id
			  AND bm.user_id = ANY($1)
		)
	`, pq.Array(matchedUserIDs)); err != nil {
		return err
	}

	_, err = tx.ExecContext(ctx, `
		DELETE FROM buddy_status_failures
		WHERE user_id = ANY($1)
	`, pq.Array(affectedUserIDs))
	return err
}

func (r *PostgresMatchWorkerRepository) findMatchedBuddyStateUserIDs(
	ctx context.Context,
	tx *sqlx.Tx,
	matchedUserIDs []string,
) ([]string, error) {
	affectedUserIDs := append([]string(nil), matchedUserIDs...)
	buddyUserIDs := []string{}
	if err := tx.SelectContext(ctx, &buddyUserIDs, `
		SELECT DISTINCT member.user_id
		FROM buddy_memberships bm
		INNER JOIN buddy_memberships member
			ON member.buddy_id = bm.buddy_id
		WHERE bm.user_id = ANY($1)
		ORDER BY member.user_id ASC
	`, pq.Array(matchedUserIDs)); err != nil {
		return nil, err
	}

	seen := make(map[string]struct{}, len(affectedUserIDs)+len(buddyUserIDs))
	dedupedUserIDs := make([]string, 0, len(affectedUserIDs)+len(buddyUserIDs))
	for _, userID := range append(affectedUserIDs, buddyUserIDs...) {
		if _, ok := seen[userID]; ok {
			continue
		}
		seen[userID] = struct{}{}
		dedupedUserIDs = append(dedupedUserIDs, userID)
	}
	return dedupedUserIDs, nil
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
