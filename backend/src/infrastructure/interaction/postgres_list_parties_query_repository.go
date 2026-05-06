package interaction

import (
	"context"
	"database/sql"

	"github.com/jmoiron/sqlx"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/repository"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var listPartiesQueryRepositoryTracer = otel.Tracer("backend/src/infrastructure/interaction/list_parties_query_repository")

type PostgresListPartiesQueryRepository struct {
	db *sqlx.DB
}

type listPartiesRow struct {
	PartyID                     string         `db:"party_id"`
	PartyStatus                 string         `db:"party_status"`
	PartyCreatedAtUnixMs        int64          `db:"party_created_at_unix_ms"`
	PartyUpdatedAtUnixMs        int64          `db:"party_updated_at_unix_ms"`
	LastMessageID               sql.NullString `db:"last_message_id"`
	LastMessageSenderID         sql.NullString `db:"last_message_sender_id"`
	LastMessageContent          sql.NullString `db:"last_message_content"`
	LastMessagePreviewImageURL  sql.NullString `db:"last_message_ogp_image_url"`
	LastMessagePreviewImageDesc sql.NullString `db:"last_message_ogp_image_description"`
	LastMessageCreatedAtMs      sql.NullInt64  `db:"last_message_created_at_unix_ms"`
	LastMessageUpdatedAtMs      sql.NullInt64  `db:"last_message_updated_at_unix_ms"`
}

func NewPostgresListPartiesQueryRepository(db *sqlx.DB) *PostgresListPartiesQueryRepository {
	return &PostgresListPartiesQueryRepository{db: db}
}

func (r *PostgresListPartiesQueryRepository) ListPartiesByUserID(
	ctx context.Context,
	userID interactionmodel.UserID,
) ([]interactionrepository.ListPartiesSummary, error) {
	ctx, span := listPartiesQueryRepositoryTracer.Start(ctx, "PostgresListPartiesQueryRepository.ListPartiesByUserID")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
		attribute.String("meshica.login_user_id", userID.Value()),
	)

	const query = `
SELECT
	p.id AS party_id,
	p.status AS party_status,
	CAST(EXTRACT(EPOCH FROM p.created_at) * 1000 AS BIGINT) AS party_created_at_unix_ms,
	CAST(EXTRACT(EPOCH FROM p.updated_at) * 1000 AS BIGINT) AS party_updated_at_unix_ms,
	lm.id AS last_message_id,
	lm.sender_id AS last_message_sender_id,
	lm.content AS last_message_content,
	lm.ogp_image_url AS last_message_ogp_image_url,
	lm.ogp_image_description AS last_message_ogp_image_description,
	CAST(EXTRACT(EPOCH FROM lm.created_at) * 1000 AS BIGINT) AS last_message_created_at_unix_ms,
	CAST(EXTRACT(EPOCH FROM lm.updated_at) * 1000 AS BIGINT) AS last_message_updated_at_unix_ms
FROM parties AS p
INNER JOIN party_memberships AS pm
	ON pm.party_id = p.id
LEFT JOIN LATERAL (
	SELECT
		m.id,
		m.sender_id,
		m.content,
		m.ogp_image_url,
		m.ogp_image_description,
		m.created_at,
		m.updated_at
	FROM messages AS m
	WHERE m.party_id = p.id
	ORDER BY m.created_at DESC, m.id DESC
	LIMIT 1
) AS lm ON TRUE
WHERE pm.user_id = $1
ORDER BY p.updated_at DESC, p.id DESC
`

	var rows []listPartiesRow
	if err := r.db.SelectContext(ctx, &rows, query, userID.Value()); err != nil {
		recordListPartiesQueryRepositoryError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Int("meshica.party_count", len(rows)))

	summaries := make([]interactionrepository.ListPartiesSummary, 0, len(rows))
	for _, row := range rows {
		summary, err := row.toSummary()
		if err != nil {
			recordListPartiesQueryRepositoryError(span, err)
			return nil, err
		}
		summaries = append(summaries, summary)
	}

	return summaries, nil
}

func recordListPartiesQueryRepositoryError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func (r listPartiesRow) toSummary() (interactionrepository.ListPartiesSummary, error) {
	status, err := interactionmodel.NewPartyStatus(r.PartyStatus)
	if err != nil {
		return interactionrepository.ListPartiesSummary{}, err
	}

	party, err := interactionmodel.NewParty(
		interactionmodel.NewPartyID(r.PartyID),
		status,
		r.PartyCreatedAtUnixMs,
		r.PartyUpdatedAtUnixMs,
		nil,
	)
	if err != nil {
		return interactionrepository.ListPartiesSummary{}, err
	}

	var lastMessage *interactionmodel.Message
	if r.LastMessageID.Valid {
		var content *interactionmodel.MessageContent
		if r.LastMessageContent.Valid {
			value, err := interactionmodel.NewMessageContent(r.LastMessageContent.String)
			if err != nil {
				return interactionrepository.ListPartiesSummary{}, err
			}
			content = &value
		}

		lastMessage = interactionmodel.NewMessageWithPreviewImage(
			interactionmodel.NewMessageID(r.LastMessageID.String),
			interactionmodel.NewPartyID(r.PartyID),
			interactionmodel.NewUserID(r.LastMessageSenderID.String),
			content,
			nullStringPtr(r.LastMessagePreviewImageURL),
			nullStringPtr(r.LastMessagePreviewImageDesc),
			r.LastMessageCreatedAtMs.Int64,
			r.LastMessageUpdatedAtMs.Int64,
		)
	}

	return interactionrepository.ListPartiesSummary{
		Party:       party,
		LastMessage: lastMessage,
	}, nil
}
