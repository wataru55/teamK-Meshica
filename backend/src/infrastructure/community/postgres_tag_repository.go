package community

import (
	"context"

	"github.com/jmoiron/sqlx"
	"github.com/lib/pq"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type PostgresTagRepository struct {
	db *sqlx.DB
}

type tagRow struct {
	ID       string `db:"id"`
	Name     string `db:"name"`
	IsActive bool   `db:"is_active"`
}

func NewPostgresTagRepository(db *sqlx.DB) *PostgresTagRepository {
	return &PostgresTagRepository{db: db}
}

func (r *PostgresTagRepository) FindActive(ctx context.Context) ([]*communitymodel.Tag, error) {
	const query = `
SELECT
	id,
	name,
	is_active
FROM tags
WHERE is_active = TRUE
`

	var rows []tagRow
	if err := r.db.SelectContext(ctx, &rows, query); err != nil {
		return nil, err
	}

	return tagRowsToDomain(rows)
}

func (r *PostgresTagRepository) FindByIDs(ctx context.Context, ids []communitymodel.TagID) ([]*communitymodel.Tag, error) {
	if len(ids) == 0 {
		return []*communitymodel.Tag{}, nil
	}

	rawIDs := make([]string, 0, len(ids))
	for _, id := range ids {
		rawIDs = append(rawIDs, id.Value())
	}

	const query = `
SELECT
	id,
	name,
	is_active
FROM tags
WHERE id = ANY($1)
`

	var rows []tagRow
	if err := r.db.SelectContext(ctx, &rows, query, pq.Array(rawIDs)); err != nil {
		return nil, err
	}

	return tagRowsToDomain(rows)
}

func tagRowsToDomain(rows []tagRow) ([]*communitymodel.Tag, error) {
	tags := make([]*communitymodel.Tag, 0, len(rows))
	for _, row := range rows {
		tag, err := row.toDomain()
		if err != nil {
			return nil, err
		}
		tags = append(tags, tag)
	}
	return tags, nil
}

func (r tagRow) toDomain() (*communitymodel.Tag, error) {
	tagID, err := communitymodel.NewTagID(r.ID)
	if err != nil {
		return nil, err
	}

	name, err := communitymodel.NewTagName(r.Name)
	if err != nil {
		return nil, err
	}

	return communitymodel.NewTag(
		tagID,
		name,
		communitymodel.NewActiveStatus(r.IsActive),
	), nil
}
