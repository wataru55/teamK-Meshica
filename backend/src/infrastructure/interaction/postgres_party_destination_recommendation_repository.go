package interaction

import (
	"context"
	"database/sql"
	"log/slog"

	"github.com/google/uuid"
	"github.com/jmoiron/sqlx"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
)

type PostgresPartyDestinationRecommendationRepository struct {
	db *sqlx.DB
}

type destinationRecommendationRequestAggregateRow struct {
	ID                string         `db:"id"`
	PartyID           string         `db:"party_id"`
	RequesterID       string         `db:"requester_id"`
	RequestedAtUnixMs int64          `db:"requested_at_unix_ms"`
	Outcome           string         `db:"outcome"`
	DestinationID     sql.NullString `db:"destination_id"`
}

type destinationRecommendationRequestBuilder struct {
	id                interactionmodel.DestinationRecommendationRequestID
	requesterID       interactionmodel.UserID
	requestedAtUnixMs int64
	outcome           interactionmodel.DestinationRecommendationOutcome
	destinationIDs    []interactionmodel.DestinationID
}

func NewPostgresPartyDestinationRecommendationRepository(db *sqlx.DB) *PostgresPartyDestinationRecommendationRepository {
	return &PostgresPartyDestinationRecommendationRepository{db: db}
}

func (r *PostgresPartyDestinationRecommendationRepository) FindByPartyID(
	ctx context.Context,
	partyID interactionmodel.PartyID,
) (*interactionmodel.PartyDestinationRecommendation, error) {
	logger := slog.With(
		"component", "postgres_party_destination_recommendation_repository",
		"operation", "FindByPartyID",
		"party_id", partyID.Value(),
	)
	logger.Info("loading party destination recommendation aggregate")

	const query = `
SELECT
	r.id,
	r.party_id,
	r.requester_id,
	CAST(EXTRACT(EPOCH FROM r.requested_at) * 1000 AS BIGINT) AS requested_at_unix_ms,
	r.outcome,
	rd.destination_id
FROM destination_recommendation_requests r
LEFT JOIN destination_recommendation_request_destinations rd
	ON rd.request_id = r.id
WHERE r.party_id = $1
ORDER BY r.requested_at ASC, r.id ASC, rd.display_order ASC
`

	var rows []destinationRecommendationRequestAggregateRow
	if err := r.db.SelectContext(ctx, &rows, query, partyID.Value()); err != nil {
		logger.Error("failed to select destination recommendation requests", "err", err)
		return nil, err
	}
	logger.Info("destination recommendation request rows selected", "row_count", len(rows))

	requests, err := destinationRecommendationRequestsFromRows(rows)
	if err != nil {
		logger.Error("failed to map destination recommendation rows to domain requests", "err", err)
		return nil, err
	}
	logger.Info("destination recommendation requests mapped", "request_count", len(requests))

	recommendation, err := interactionmodel.NewPartyDestinationRecommendation(partyID, requests)
	if err != nil {
		logger.Error("failed to build party destination recommendation aggregate", "err", err)
		return nil, err
	}
	logger.Info("party destination recommendation aggregate loaded", "request_count", len(recommendation.Requests()))
	return &recommendation, nil
}

func (r *PostgresPartyDestinationRecommendationRepository) Save(
	ctx context.Context,
	recommendation *interactionmodel.PartyDestinationRecommendation,
	recommendedDestinations []interactionmodel.Destination,
) error {
	if recommendation == nil {
		slog.Warn(
			"skip saving nil party destination recommendation aggregate",
			"component", "postgres_party_destination_recommendation_repository",
			"operation", "Save",
		)
		return nil
	}

	logger := slog.With(
		"component", "postgres_party_destination_recommendation_repository",
		"operation", "Save",
		"party_id", recommendation.PartyID().Value(),
		"request_count", len(recommendation.Requests()),
		"recommended_destination_count", len(recommendedDestinations),
	)
	logger.Info("saving party destination recommendation aggregate")

	tx, err := r.db.BeginTxx(ctx, nil)
	if err != nil {
		logger.Error("failed to begin transaction", "err", err)
		return err
	}
	logger.Info("transaction started")
	defer tx.Rollback()

	if err := upsertDestinations(ctx, tx, recommendedDestinations, logger); err != nil {
		logger.Error("failed to upsert recommended destinations", "err", err)
		return err
	}
	logger.Info("recommended destinations upserted")

	for _, request := range recommendation.Requests() {
		outcomeValue, include, err := destinationRecommendationOutcomeValueFromRequestStatus(request.Status())
		if err != nil {
			logger.Error(
				"failed to map request status to persistence outcome",
				"request_id", request.ID().Value(),
				"status", request.Status().Value(),
				"err", err,
			)
			return err
		}
		if !include {
			logger.Info(
				"skipping non-terminal destination recommendation request",
				"request_id", request.ID().Value(),
				"status", request.Status().Value(),
			)
			continue
		}

		if err := insertDestinationRecommendationRequest(ctx, tx, recommendation.PartyID(), request, outcomeValue); err != nil {
			logger.Error(
				"failed to insert destination recommendation request",
				"request_id", request.ID().Value(),
				"status", request.Status().Value(),
				"outcome", outcomeValue,
				"err", err,
			)
			return err
		}
		logger.Info(
			"destination recommendation request inserted or already existed",
			"request_id", request.ID().Value(),
			"status", request.Status().Value(),
			"outcome", outcomeValue,
		)
		if err := insertExistingDestinationRecommendationRequestDestinations(ctx, tx, request); err != nil {
			logger.Error(
				"failed to insert destination recommendation request destinations",
				"request_id", request.ID().Value(),
				"destination_ids", destinationIDValues(request.DestinationIDs()),
				"err", err,
			)
			return err
		}
		logger.Info(
			"destination recommendation request destinations inserted or already existed",
			"request_id", request.ID().Value(),
			"destination_ids", destinationIDValues(request.DestinationIDs()),
		)
	}

	if err := tx.Commit(); err != nil {
		logger.Error("failed to commit transaction", "err", err)
		return err
	}
	logger.Info("party destination recommendation aggregate saved")
	return nil
}

func upsertDestinations(
	ctx context.Context,
	tx *sqlx.Tx,
	destinations []interactionmodel.Destination,
	logger *slog.Logger,
) error {
	const query = `
INSERT INTO destinations (
	id,
	name,
	latitude,
	longitude,
	url,
	image_url
) VALUES (
	$1,
	$2,
	$3,
	$4,
	$5,
	$6
)
ON CONFLICT (id) DO UPDATE SET
	name = EXCLUDED.name,
	latitude = EXCLUDED.latitude,
	longitude = EXCLUDED.longitude,
	url = EXCLUDED.url,
	image_url = COALESCE(EXCLUDED.image_url, destinations.image_url),
	updated_at = CURRENT_TIMESTAMP
`

	for _, destination := range destinations {
		logger.Info(
			"upserting destination",
			"destination_id", destination.ID().Value(),
			"name", destination.Name(),
			"latitude", destination.Latitude(),
			"longitude", destination.Longitude(),
			"url", destination.URL(),
			"image_url", destination.ImageURL(),
		)
		if _, err := tx.ExecContext(
			ctx,
			query,
			destination.ID().Value(),
			destination.Name(),
			destination.Latitude(),
			destination.Longitude(),
			destination.URL(),
			stringPtrValue(destination.ImageURL()),
		); err != nil {
			logger.Error(
				"failed to upsert destination",
				"destination_id", destination.ID().Value(),
				"err", err,
			)
			return err
		}
		logger.Info("destination upserted", "destination_id", destination.ID().Value())
	}
	return nil
}

func destinationRecommendationRequestsFromRows(
	rows []destinationRecommendationRequestAggregateRow,
) ([]interactionmodel.PartyDestinationRecommendationRequest, error) {
	builders := make([]destinationRecommendationRequestBuilder, 0)
	builderIndexByID := make(map[string]int, len(rows))

	for _, row := range rows {
		index, exists := builderIndexByID[row.ID]
		if !exists {
			outcome, err := interactionmodel.NewDestinationRecommendationOutcome(row.Outcome)
			if err != nil {
				return nil, err
			}
			index = len(builders)
			builderIndexByID[row.ID] = index
			builders = append(builders, destinationRecommendationRequestBuilder{
				id:                interactionmodel.NewDestinationRecommendationRequestID(row.ID),
				requesterID:       interactionmodel.NewUserID(row.RequesterID),
				requestedAtUnixMs: row.RequestedAtUnixMs,
				outcome:           outcome,
				destinationIDs:    nil,
			})
		}

		if row.DestinationID.Valid {
			builders[index].destinationIDs = append(
				builders[index].destinationIDs,
				interactionmodel.NewDestinationID(row.DestinationID.String),
			)
		}
	}

	requests := make([]interactionmodel.PartyDestinationRecommendationRequest, 0, len(builders))
	for _, builder := range builders {
		request, include, err := builder.toDomain()
		if err != nil {
			return nil, err
		}
		if include {
			requests = append(requests, request)
		}
	}
	return requests, nil
}

func (b destinationRecommendationRequestBuilder) toDomain() (
	interactionmodel.PartyDestinationRecommendationRequest,
	bool,
	error,
) {
	statusValue, include := destinationRecommendationRequestStatusValueFromOutcome(b.outcome, len(b.destinationIDs) > 0)
	if !include {
		return interactionmodel.PartyDestinationRecommendationRequest{}, false, nil
	}

	status, err := interactionmodel.NewDestinationRecommendationRequestStatus(statusValue)
	if err != nil {
		return interactionmodel.PartyDestinationRecommendationRequest{}, false, err
	}

	var destinationIDs []interactionmodel.DestinationID
	if status.Value() == interactionmodel.DestinationRecommendationRequestStatusSucceeded {
		destinationIDs = b.destinationIDs
	}

	request, err := interactionmodel.NewPartyDestinationRecommendationRequest(
		b.id,
		b.requesterID,
		b.requestedAtUnixMs,
		status,
		destinationIDs,
	)
	if err != nil {
		return interactionmodel.PartyDestinationRecommendationRequest{}, false, err
	}
	return request, true, nil
}

func destinationRecommendationRequestStatusValueFromOutcome(
	outcome interactionmodel.DestinationRecommendationOutcome,
	hasDestinationIDs bool,
) (string, bool) {
	switch outcome.Value() {
	case interactionmodel.DestinationRecommendationOutcomeSucceeded:
		if hasDestinationIDs {
			return interactionmodel.DestinationRecommendationRequestStatusSucceeded, true
		}
		return interactionmodel.DestinationRecommendationRequestStatusNoDestinationFound, true
	case interactionmodel.DestinationRecommendationOutcomeNoDestinationFound:
		return interactionmodel.DestinationRecommendationRequestStatusNoDestinationFound, true
	case interactionmodel.DestinationRecommendationOutcomeFailed:
		return interactionmodel.DestinationRecommendationRequestStatusFailed, true
	case interactionmodel.DestinationRecommendationOutcomeRateLimited:
		return "", false
	default:
		return "", false
	}
}

func destinationRecommendationOutcomeValueFromRequestStatus(
	status interactionmodel.DestinationRecommendationRequestStatus,
) (string, bool, error) {
	switch status.Value() {
	case interactionmodel.DestinationRecommendationRequestStatusRequested:
		return "", false, nil
	case interactionmodel.DestinationRecommendationRequestStatusSucceeded:
		return interactionmodel.DestinationRecommendationOutcomeSucceeded, true, nil
	case interactionmodel.DestinationRecommendationRequestStatusNoDestinationFound:
		return interactionmodel.DestinationRecommendationOutcomeNoDestinationFound, true, nil
	case interactionmodel.DestinationRecommendationRequestStatusFailed:
		return interactionmodel.DestinationRecommendationOutcomeFailed, true, nil
	default:
		return "", false, interactionmodel.ErrInvalidDestinationRecommendationRequestStatus
	}
}

func insertDestinationRecommendationRequest(
	ctx context.Context,
	tx *sqlx.Tx,
	partyID interactionmodel.PartyID,
	request interactionmodel.PartyDestinationRecommendationRequest,
	outcomeValue string,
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
ON CONFLICT (id) DO NOTHING
`

	_, err := tx.ExecContext(
		ctx,
		query,
		request.ID().Value(),
		partyID.Value(),
		request.RequesterID().Value(),
		request.RequestedAtUnixMs(),
		outcomeValue,
	)
	return err
}

func insertExistingDestinationRecommendationRequestDestinations(
	ctx context.Context,
	tx *sqlx.Tx,
	request interactionmodel.PartyDestinationRecommendationRequest,
) error {
	const query = `
INSERT INTO destination_recommendation_request_destinations (
	id,
	request_id,
	destination_id,
	display_order
)
SELECT
	$1,
	$2,
	$3,
	$4
WHERE EXISTS (
	SELECT 1
	FROM destinations
	WHERE id = $3
)
ON CONFLICT ON CONSTRAINT uq_dest_rec_request_destinations_request_display_order DO NOTHING
`

	for displayOrder, destinationID := range request.DestinationIDs() {
		slog.Info(
			"inserting destination recommendation request destination",
			"component", "postgres_party_destination_recommendation_repository",
			"operation", "insertExistingDestinationRecommendationRequestDestinations",
			"request_id", request.ID().Value(),
			"destination_id", destinationID.Value(),
			"display_order", displayOrder,
		)
		if _, err := tx.ExecContext(
			ctx,
			query,
			uuid.NewString(),
			request.ID().Value(),
			destinationID.Value(),
			displayOrder,
		); err != nil {
			slog.Error(
				"failed to insert destination recommendation request destination",
				"component", "postgres_party_destination_recommendation_repository",
				"operation", "insertExistingDestinationRecommendationRequestDestinations",
				"request_id", request.ID().Value(),
				"destination_id", destinationID.Value(),
				"display_order", displayOrder,
				"err", err,
			)
			return err
		}
		slog.Info(
			"destination recommendation request destination inserted or already existed",
			"component", "postgres_party_destination_recommendation_repository",
			"operation", "insertExistingDestinationRecommendationRequestDestinations",
			"request_id", request.ID().Value(),
			"destination_id", destinationID.Value(),
			"display_order", displayOrder,
		)
	}
	return nil
}

func destinationIDValues(destinationIDs []interactionmodel.DestinationID) []string {
	values := make([]string, 0, len(destinationIDs))
	for _, destinationID := range destinationIDs {
		values = append(values, destinationID.Value())
	}
	return values
}
