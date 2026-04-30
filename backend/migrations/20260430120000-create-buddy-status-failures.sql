-- +migrate Up
CREATE TABLE buddy_status_failures (
    user_id UUID NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('failed')),
    related_user_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_buddy_status_failures
        PRIMARY KEY (user_id),
    CONSTRAINT fk_buddy_status_failures_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_buddy_status_failures_related_user
        FOREIGN KEY (related_user_id) REFERENCES users(id)
        ON DELETE SET NULL
);

CREATE TRIGGER trg_buddy_status_failures_set_updated_at
BEFORE UPDATE ON buddy_status_failures
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_buddy_status_failures_created_at
    ON buddy_status_failures (created_at);

-- +migrate Down
DROP INDEX IF EXISTS idx_buddy_status_failures_created_at;
DROP TRIGGER IF EXISTS trg_buddy_status_failures_set_updated_at ON buddy_status_failures;
DROP TABLE IF EXISTS buddy_status_failures;
