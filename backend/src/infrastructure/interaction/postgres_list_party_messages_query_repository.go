package interaction

import (
	"context"
	"database/sql"

	"github.com/jmoiron/sqlx"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var listPartyMessagesQueryRepositoryTracer = otel.Tracer("backend/src/infrastructure/interaction/list_party_messages_query_repository")

type PostgresListPartyMessagesQueryRepository struct {
	db *sqlx.DB
}

type listPartyMessagesRow struct {
	ID                      string         `db:"id"`
	PartyID                 string         `db:"party_id"`
	SenderID                string         `db:"sender_id"`
	Content                 sql.NullString `db:"content"`
	PreviewImageURL         sql.NullString `db:"ogp_image_url"`
	PreviewImageDescription sql.NullString `db:"ogp_image_description"`
	CreatedAtUnixMs         int64          `db:"created_at_unix_ms"`
	UpdatedAtUnixMs         int64          `db:"updated_at_unix_ms"`
}

func NewPostgresListPartyMessagesQueryRepository(db *sqlx.DB) *PostgresListPartyMessagesQueryRepository {
	return &PostgresListPartyMessagesQueryRepository{db: db}
}

func (r *PostgresListPartyMessagesQueryRepository) ListLatestPartyMessages(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	limit int32,
) ([]*interactionmodel.Message, error) {
	ctx, span := listPartyMessagesQueryRepositoryTracer.Start(ctx, "PostgresListPartyMessagesQueryRepository.ListLatestPartyMessages")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
		attribute.String("meshica.party_id", partyID.Value()),
		attribute.Int64("meshica.limit", int64(limit)),
	)

	const query = `
SELECT
	m.id,
	m.party_id,
	m.sender_id,
	m.content,
	m.ogp_image_url,
	m.ogp_image_description,
	CAST(EXTRACT(EPOCH FROM m.created_at) * 1000 AS BIGINT) AS created_at_unix_ms,
	CAST(EXTRACT(EPOCH FROM m.updated_at) * 1000 AS BIGINT) AS updated_at_unix_ms
FROM messages AS m
WHERE m.party_id = $1
ORDER BY m.created_at DESC, m.id DESC
LIMIT $2
`

	messages, err := r.listByQuery(ctx, query, partyID.Value(), limit)
	if err != nil {
		recordListPartyMessagesQueryRepositoryError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Int("meshica.message_count", len(messages)))
	return messages, nil
}

func (r *PostgresListPartyMessagesQueryRepository) ListPartyMessagesBefore(
	ctx context.Context,
	partyID interactionmodel.PartyID,
	beforeMessageID interactionmodel.MessageID,
	limit int32,
) ([]*interactionmodel.Message, error) {
	ctx, span := listPartyMessagesQueryRepositoryTracer.Start(ctx, "PostgresListPartyMessagesQueryRepository.ListPartyMessagesBefore")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "SELECT"),
		attribute.String("meshica.party_id", partyID.Value()),
		attribute.String("meshica.before_message_id", beforeMessageID.Value()),
		attribute.Int64("meshica.limit", int64(limit)),
	)

	const query = `
SELECT
	m.id,
	m.party_id,
	m.sender_id,
	m.content,
	m.ogp_image_url,
	m.ogp_image_description,
	CAST(EXTRACT(EPOCH FROM m.created_at) * 1000 AS BIGINT) AS created_at_unix_ms,
	CAST(EXTRACT(EPOCH FROM m.updated_at) * 1000 AS BIGINT) AS updated_at_unix_ms
FROM messages AS m
WHERE m.party_id = $1
  AND (m.created_at, m.id) < (
    SELECT created_at, id
    FROM messages
    WHERE id = $2
  )
ORDER BY m.created_at DESC, m.id DESC
LIMIT $3
`

	messages, err := r.listByQuery(ctx, query, partyID.Value(), beforeMessageID.Value(), limit)
	if err != nil {
		recordListPartyMessagesQueryRepositoryError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Int("meshica.message_count", len(messages)))
	return messages, nil
}

func (r *PostgresListPartyMessagesQueryRepository) listByQuery(
	ctx context.Context,
	query string,
	args ...any,
) ([]*interactionmodel.Message, error) {
	var rows []listPartyMessagesRow
	if err := r.db.SelectContext(ctx, &rows, query, args...); err != nil {
		return nil, err
	}

	messages := make([]*interactionmodel.Message, 0, len(rows))
	for _, row := range rows {
		message, err := row.toDomain()
		if err != nil {
			return nil, err
		}
		messages = append(messages, message)
	}
	return messages, nil
}

func (r listPartyMessagesRow) toDomain() (*interactionmodel.Message, error) {
	var content *interactionmodel.MessageContent
	if r.Content.Valid {
		value, err := interactionmodel.NewMessageContent(r.Content.String)
		if err != nil {
			return nil, err
		}
		content = &value
	}

	return interactionmodel.NewMessageWithPreviewImage(
		interactionmodel.NewMessageID(r.ID),
		interactionmodel.NewPartyID(r.PartyID),
		interactionmodel.NewUserID(r.SenderID),
		content,
		nullStringPtr(r.PreviewImageURL),
		nullStringPtr(r.PreviewImageDescription),
		r.CreatedAtUnixMs,
		r.UpdatedAtUnixMs,
	), nil
}

func recordListPartyMessagesQueryRepositoryError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
