-- +migrate Up
CREATE TABLE buddies (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER trg_buddies_set_updated_at
BEFORE UPDATE ON buddies
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TABLE buddy_memberships (
    buddy_id UUID NOT NULL,
    user_id UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (buddy_id, user_id),
    CONSTRAINT fk_buddy_memberships_buddy
        FOREIGN KEY (buddy_id) REFERENCES buddies(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_buddy_memberships_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE RESTRICT,
    CONSTRAINT uq_buddy_memberships_user UNIQUE (user_id)
);

CREATE INDEX idx_buddy_memberships_user_id ON buddy_memberships (user_id);

-- +migrate Down
DROP INDEX IF EXISTS idx_buddy_memberships_user_id;
DROP TABLE IF EXISTS buddy_memberships;
DROP TRIGGER IF EXISTS trg_buddies_set_updated_at ON buddies;
DROP TABLE IF EXISTS buddies;
