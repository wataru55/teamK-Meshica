-- +migrate Up
CREATE TABLE destination_recommendation_destinations (
    id UUID PRIMARY KEY,
    request_id UUID NOT NULL,
    display_order INTEGER NOT NULL,
    name TEXT NOT NULL,
    url TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_destination_recommendation_destinations_request
        FOREIGN KEY (request_id) REFERENCES destination_recommendation_requests(id)
        ON DELETE CASCADE,
    CONSTRAINT uq_dest_rec_destinations_request_display_order
        UNIQUE (request_id, display_order)
);

CREATE TRIGGER trg_destination_recommendation_destinations_set_updated_at
BEFORE UPDATE ON destination_recommendation_destinations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- +migrate Down
DROP TRIGGER IF EXISTS trg_destination_recommendation_destinations_set_updated_at
    ON destination_recommendation_destinations;
DROP TABLE IF EXISTS destination_recommendation_destinations;
