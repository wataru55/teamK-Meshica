package interaction

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type PostgresDestinationRecommendationRequestRepository struct {
	db *sqlx.DB
}

type destinationRecommendationRequestRow struct {
	ID                string `db:"id"`
	PartyID           string `db:"party_id"`
	RequesterID       string `db:"requester_id"`
	RequestedAtUnixMs int64  `db:"requested_at_unix_ms"`
	Outcome           string `db:"outcome"`
}

func NewPostgresDestinationRecommendationRequestRepository(db *sqlx.DB) *PostgresDestinationRecommendationRequestRepository {
	return &PostgresDestinationRecommendationRequestRepository{db: db}
}

func (r *PostgresDestinationRecommendationRequestRepository) FindLatestByPartyID(
	ctx context.Context,
	partyID interactionmodel.PartyID,
) (*interactionmodel.DestinationRecommendationRequest, error) {
	const query = `
SELECT
	id,
	party_id,
	requester_id,
	CAST(EXTRACT(EPOCH FROM requested_at) * 1000 AS BIGINT) AS requested_at_unix_ms,
	outcome
FROM destination_recommendation_requests
WHERE party_id = $1
ORDER BY requested_at DESC, id DESC
LIMIT 1
`

	var row destinationRecommendationRequestRow
	if err := r.db.GetContext(ctx, &row, query, partyID.Value()); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}
	return row.toDomain()
}

func (r *PostgresDestinationRecommendationRequestRepository) Create(
	ctx context.Context,
	request interactionmodel.DestinationRecommendationRequest,
) error {
	const query = `
INSERT INTO destination_recommendation_requests (
	id,
	party_id,
	requester_id,
	requested_at,
	outcome
) VALUES (
	$1,
	$2,
	$3,
	TO_TIMESTAMP($4::double precision / 1000.0),
	$5
)
`

	_, err := r.db.ExecContext(
		ctx,
		query,
		request.ID().Value(),
		request.PartyID().Value(),
		request.RequesterID().Value(),
		request.RequestedAtUnixMs(),
		request.Outcome().Value(),
	)
	return err
}

func (r destinationRecommendationRequestRow) toDomain() (*interactionmodel.DestinationRecommendationRequest, error) {
	outcome, err := interactionmodel.NewDestinationRecommendationOutcome(r.Outcome)
	if err != nil {
		return nil, err
	}

	request := interactionmodel.NewDestinationRecommendationRequest(
		interactionmodel.NewDestinationRecommendationRequestID(r.ID),
		interactionmodel.NewPartyID(r.PartyID),
		interactionmodel.NewUserID(r.RequesterID),
		r.RequestedAtUnixMs,
		outcome,
	)
	return &request, nil
}
