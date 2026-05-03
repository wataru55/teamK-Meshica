package interaction

import (
	"context"

	"github.com/jmoiron/sqlx"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
)

type PostgresPartyTopicRecommendationRepository struct {
	db *sqlx.DB
}

var _ interactionrepository.PartyTopicRecommendationRepository = (*PostgresPartyTopicRecommendationRepository)(nil)

type topicRecommendationRequestRow struct {
	ID                 string `db:"id"`
	PartyID            string `db:"party_id"`
	RequesterID        string `db:"requester_id"`
	RequestedAtUnixMs  int64  `db:"requested_at_unix_ms"`
	Status             string `db:"status"`
	ProposedTopicCount int    `db:"proposed_topic_count"`
}

func NewPostgresPartyTopicRecommendationRepository(db *sqlx.DB) *PostgresPartyTopicRecommendationRepository {
	return &PostgresPartyTopicRecommendationRepository{db: db}
}

func (r *PostgresPartyTopicRecommendationRepository) FindByPartyID(
	ctx context.Context,
	partyID interactionmodel.PartyID,
) (*interactionmodel.PartyTopicRecommendation, error) {
	// TODO: PartyTopicRecommendation を transaction / lock の境界として扱う。
	// 現状は FindByPartyID と Save が別 call なので、同じ party への同時 request が
	// 同じ履歴を読んで両方 rate limit を通過する可能性がある。
	// request 予約前に party row を lock するか、aggregate root 用 row を導入する。
	const query = `
SELECT
	id,
	party_id,
	requester_id,
	CAST(EXTRACT(EPOCH FROM created_at) * 1000 AS BIGINT) AS requested_at_unix_ms,
	status,
	proposed_topic_count
FROM topic_recommendation_requests
WHERE party_id = $1
ORDER BY created_at ASC, id ASC
`

	var rows []topicRecommendationRequestRow
	if err := r.db.SelectContext(ctx, &rows, query, partyID.Value()); err != nil {
		return nil, err
	}
	if len(rows) == 0 {
		return nil, nil
	}

	requests := make([]interactionmodel.PartyTopicRecommendationRequest, 0, len(rows))
	for _, row := range rows {
		request, err := row.toDomain()
		if err != nil {
			return nil, err
		}
		requests = append(requests, request)
	}

	recommendation, err := interactionmodel.NewPartyTopicRecommendation(partyID, requests)
	if err != nil {
		return nil, err
	}
	return &recommendation, nil
}

func (r *PostgresPartyTopicRecommendationRepository) Save(
	ctx context.Context,
	recommendation *interactionmodel.PartyTopicRecommendation,
) error {
	if recommendation == nil {
		return nil
	}

	tx, err := r.db.BeginTxx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()

	for _, request := range recommendation.Requests() {
		if err := upsertTopicRecommendationRequest(ctx, tx, recommendation.PartyID(), request); err != nil {
			return err
		}
	}

	return tx.Commit()
}

func (r topicRecommendationRequestRow) toDomain() (interactionmodel.PartyTopicRecommendationRequest, error) {
	status, err := interactionmodel.NewTopicRecommendationRequestStatus(r.Status)
	if err != nil {
		return interactionmodel.PartyTopicRecommendationRequest{}, err
	}
	return interactionmodel.NewPartyTopicRecommendationRequest(
		interactionmodel.NewTopicRecommendationRequestID(r.ID),
		interactionmodel.NewUserID(r.RequesterID),
		r.RequestedAtUnixMs,
		status,
		r.ProposedTopicCount,
	)
}

func upsertTopicRecommendationRequest(
	ctx context.Context,
	tx *sqlx.Tx,
	partyID interactionmodel.PartyID,
	request interactionmodel.PartyTopicRecommendationRequest,
) error {
	const query = `
INSERT INTO topic_recommendation_requests (
	id,
	party_id,
	requester_id,
	status,
	proposed_topic_count,
	created_at,
	updated_at
) VALUES (
	$1,
	$2,
	$3,
	$4,
	$5,
	TO_TIMESTAMP($6::double precision / 1000.0),
	TO_TIMESTAMP($6::double precision / 1000.0)
)
ON CONFLICT (id) DO UPDATE SET
	status = EXCLUDED.status,
	proposed_topic_count = EXCLUDED.proposed_topic_count,
	updated_at = CURRENT_TIMESTAMP
`

	_, err := tx.ExecContext(
		ctx,
		query,
		request.ID().Value(),
		partyID.Value(),
		request.RequesterID().Value(),
		request.Status().Value(),
		request.ProposedTopicCount(),
		request.RequestedAtUnixMs(),
	)
	return err
}
