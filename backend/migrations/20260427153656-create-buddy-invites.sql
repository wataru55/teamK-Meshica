
-- +migrate Up
CREATE TABLE buddy_invites (
    id UUID PRIMARY KEY,
    code_hash TEXT NOT NULL,
    owner_user_id UUID NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    consumed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_buddy_invites_owner_user
        FOREIGN KEY (owner_user_id) REFERENCES users(id)
        ON DELETE CASCADE,
    CONSTRAINT chk_buddy_invites_expires_after_created
        CHECK (expires_at > created_at),
    CONSTRAINT chk_buddy_invites_consumed_after_created
        CHECK (consumed_at IS NULL OR consumed_at >= created_at)
);

CREATE TRIGGER trg_buddy_invites_set_updated_at
BEFORE UPDATE ON buddy_invites
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_buddy_invites_code_hash ON buddy_invites (code_hash);
CREATE INDEX idx_buddy_invites_owner_user_reusable
    ON buddy_invites (owner_user_id, expires_at)
    WHERE consumed_at IS NULL;

-- +migrate Down
DROP INDEX IF EXISTS idx_buddy_invites_owner_user_reusable;
DROP INDEX IF EXISTS idx_buddy_invites_code_hash;
DROP TRIGGER IF EXISTS trg_buddy_invites_set_updated_at ON buddy_invites;
DROP TABLE IF EXISTS buddy_invites;
