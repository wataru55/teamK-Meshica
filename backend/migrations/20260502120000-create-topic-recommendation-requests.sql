-- +migrate Up
CREATE TABLE topic_recommendation_requests (
    id UUID PRIMARY KEY,
    party_id UUID NOT NULL,
    requester_id UUID NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('requested', 'succeeded', 'failed')),
    proposed_topic_count INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_topic_recommendation_requests_party
        FOREIGN KEY (party_id) REFERENCES parties(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_topic_recommendation_requests_requester
        FOREIGN KEY (requester_id) REFERENCES users(id)
        ON DELETE RESTRICT,
    CONSTRAINT chk_topic_recommendation_requests_proposed_topic_count
        CHECK (
            (status = 'succeeded' AND proposed_topic_count = 3)
            OR (status IN ('requested', 'failed') AND proposed_topic_count = 0)
        )
);

CREATE TRIGGER trg_topic_recommendation_requests_set_updated_at
BEFORE UPDATE ON topic_recommendation_requests
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_topic_recommendation_requests_party_created_at
    ON topic_recommendation_requests (party_id, created_at DESC);

CREATE INDEX idx_topic_recommendation_requests_requester_id
    ON topic_recommendation_requests (requester_id);

-- +migrate Down
DROP INDEX IF EXISTS idx_topic_recommendation_requests_requester_id;
DROP INDEX IF EXISTS idx_topic_recommendation_requests_party_created_at;
DROP TRIGGER IF EXISTS trg_topic_recommendation_requests_set_updated_at
    ON topic_recommendation_requests;
DROP TABLE IF EXISTS topic_recommendation_requests;
