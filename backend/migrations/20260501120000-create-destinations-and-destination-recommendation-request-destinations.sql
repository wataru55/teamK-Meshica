-- +migrate Up
CREATE TABLE destinations (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    url TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER trg_destinations_set_updated_at
BEFORE UPDATE ON destinations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TABLE destination_recommendation_request_destinations (
    id UUID PRIMARY KEY,
    request_id UUID NOT NULL,
    destination_id TEXT NOT NULL,
    display_order INTEGER NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_destination_recommendation_request_destinations_request
        FOREIGN KEY (request_id) REFERENCES destination_recommendation_requests(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_destination_recommendation_request_destinations_destination
        FOREIGN KEY (destination_id) REFERENCES destinations(id)
        ON DELETE RESTRICT,
    CONSTRAINT uq_dest_rec_request_destinations_request_display_order
        UNIQUE (request_id, display_order)
);

CREATE TRIGGER trg_destination_recommendation_request_destinations_set_updated_at
BEFORE UPDATE ON destination_recommendation_request_destinations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_dest_rec_request_destinations_destination_id
    ON destination_recommendation_request_destinations (destination_id);

-- +migrate Down
DROP INDEX IF EXISTS idx_dest_rec_request_destinations_destination_id;
DROP TRIGGER IF EXISTS trg_destination_recommendation_request_destinations_set_updated_at
    ON destination_recommendation_request_destinations;
DROP TABLE IF EXISTS destination_recommendation_request_destinations;
DROP TRIGGER IF EXISTS trg_destinations_set_updated_at ON destinations;
DROP TABLE IF EXISTS destinations;
