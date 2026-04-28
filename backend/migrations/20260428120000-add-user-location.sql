-- +migrate Up
CREATE EXTENSION IF NOT EXISTS postgis;

ALTER TABLE users
    ADD COLUMN location GEOGRAPHY(POINT, 4326);

CREATE INDEX idx_users_location_gist
    ON users
    USING GIST (location)
    WHERE location IS NOT NULL;

-- +migrate Down
DROP INDEX IF EXISTS idx_users_location_gist;

ALTER TABLE users
    DROP COLUMN IF EXISTS location;
