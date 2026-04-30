-- +migrate Up
CREATE TABLE destination_recommendation_requests (
    id UUID PRIMARY KEY,
    party_id UUID NOT NULL,
    requester_id UUID NOT NULL,
    requested_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    outcome TEXT NOT NULL CHECK (outcome IN ('succeeded', 'no_destination_found', 'rate_limited', 'failed')),
    CONSTRAINT fk_destination_recommendation_requests_party
        FOREIGN KEY (party_id) REFERENCES parties(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_destination_recommendation_requests_requester
        FOREIGN KEY (requester_id) REFERENCES users(id)
        ON DELETE RESTRICT
);

CREATE INDEX idx_destination_recommendation_requests_party_requested_at
    ON destination_recommendation_requests (party_id, requested_at DESC);

-- +migrate Down
DROP INDEX IF EXISTS idx_destination_recommendation_requests_party_requested_at;
DROP TABLE IF EXISTS destination_recommendation_requests;
