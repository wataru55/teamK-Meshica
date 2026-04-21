
-- +migrate Up
CREATE SCHEMA IF NOT EXISTS public;

-- +migrate StatementBegin
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
-- +migrate StatementEnd

-- +migrate Down
-- +migrate StatementBegin
DROP FUNCTION IF EXISTS set_updated_at();
-- +migrate StatementEnd
