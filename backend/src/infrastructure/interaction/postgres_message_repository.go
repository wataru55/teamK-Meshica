package interaction

import (
	"context"
	"database/sql"
	"errors"

	"github.com/jmoiron/sqlx"

	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

var messageRepositoryTracer = otel.Tracer("backend/src/infrastructure/interaction/message_repository")

type PostgresMessageRepository struct {
	db *sqlx.DB
}

type messageRow struct {
	ID                      string         `db:"id"`
	PartyID                 string         `db:"party_id"`
	SenderID                string         `db:"sender_id"`
	Content                 sql.NullString `db:"content"`
	PreviewImageURL         sql.NullString `db:"ogp_image_url"`
	PreviewImageDescription sql.NullString `db:"ogp_image_description"`
	CreatedAtUnixMs         int64          `db:"created_at_unix_ms"`
	UpdatedAtUnixMs         int64          `db:"updated_at_unix_ms"`
}

func NewPostgresMessageRepository(db *sqlx.DB) *PostgresMessageRepository {
	return &PostgresMessageRepository{db: db}
}

func (r *PostgresMessageRepository) FindByID(
	ctx context.Context,
	id interactionmodel.MessageID,
) (*interactionmodel.Message, error) {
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
WHERE m.id = $1
`

	var row messageRow
	if err := r.db.GetContext(ctx, &row, query, id.Value()); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}

	return row.toDomain()
}

func (r *PostgresMessageRepository) ListByPartyID(
	ctx context.Context,
	partyID interactionmodel.PartyID,
) ([]*interactionmodel.Message, error) {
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
`

	var rows []messageRow
	if err := r.db.SelectContext(ctx, &rows, query, partyID.Value()); err != nil {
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

func (r *PostgresMessageRepository) Create(
	ctx context.Context,
	message *interactionmodel.Message,
) error {
	ctx, span := messageRepositoryTracer.Start(ctx, "PostgresMessageRepository.Create")
	defer span.End()
	span.SetAttributes(
		attribute.String("db.system", "postgresql"),
		attribute.String("db.operation", "INSERT"),
		attribute.String("meshica.message_id", message.ID().Value()),
		attribute.String("meshica.party_id", message.PartyID().Value()),
		attribute.String("meshica.sender_id", message.SenderID().Value()),
		attribute.Bool("meshica.has_content", message.Content() != nil),
	)

	const query = `
INSERT INTO messages (
	id,
	party_id,
	sender_id,
	content,
	ogp_image_url,
	ogp_image_description,
	created_at,
	updated_at
) VALUES (
	$1,
	$2,
	$3,
	$4,
	$5,
	$6,
	TO_TIMESTAMP($7::double precision / 1000.0),
	TO_TIMESTAMP($8::double precision / 1000.0)
)
`

	var content any
	if message.Content() != nil {
		content = message.Content().Value()
	}

	_, err := r.db.ExecContext(
		ctx,
		query,
		message.ID().Value(),
		message.PartyID().Value(),
		message.SenderID().Value(),
		content,
		stringPtrValue(message.PreviewImageURL()),
		stringPtrValue(message.PreviewImageDescription()),
		message.CreatedAtUnixMs(),
		message.UpdatedAtUnixMs(),
	)
	if err != nil {
		recordMessageRepositoryError(span, err)
	}
	return err
}

func (r messageRow) toDomain() (*interactionmodel.Message, error) {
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

func nullStringPtr(value sql.NullString) *string {
	if !value.Valid {
		return nil
	}
	return &value.String
}

func stringPtrValue(value *string) any {
	if value == nil {
		return nil
	}
	return *value
}

func recordMessageRepositoryError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}
