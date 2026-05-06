-- +migrate Up
ALTER TABLE destinations
    ADD COLUMN image_url TEXT;

-- +migrate Down
ALTER TABLE destinations
    DROP COLUMN IF EXISTS image_url;
