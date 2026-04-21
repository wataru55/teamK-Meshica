-- +migrate Up
CREATE TABLE party_memberships (
    party_id UUID NOT NULL,
    user_id UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (party_id, user_id),
    CONSTRAINT fk_party_memberships_party
        FOREIGN KEY (party_id) REFERENCES parties(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_party_memberships_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE RESTRICT
);

CREATE INDEX idx_party_memberships_user_id ON party_memberships (user_id);

-- +migrate Down
DROP INDEX IF EXISTS idx_party_memberships_user_id;
DROP TABLE IF EXISTS party_memberships;
