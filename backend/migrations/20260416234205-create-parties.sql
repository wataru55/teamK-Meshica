-- +migrate Up
CREATE TABLE parties (
    id UUID PRIMARY KEY,
    status TEXT NOT NULL CHECK (status IN ('waiting', 'active', 'archive', 'canceled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER trg_parties_set_updated_at
BEFORE UPDATE ON parties
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- +migrate Down
DROP TRIGGER IF EXISTS trg_parties_set_updated_at ON parties;
DROP TABLE IF EXISTS parties;
