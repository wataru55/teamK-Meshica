-- +migrate Up
CREATE TABLE party_read_states (
    party_id UUID NOT NULL,
    user_id UUID NOT NULL,
    last_read_message_id UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (party_id, user_id),
    CONSTRAINT fk_party_read_states_party
        FOREIGN KEY (party_id) REFERENCES parties(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_party_read_states_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_party_read_states_message
        FOREIGN KEY (last_read_message_id) REFERENCES messages(id)
        ON DELETE RESTRICT
);

CREATE TRIGGER trg_party_read_states_set_updated_at
BEFORE UPDATE ON party_read_states
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_party_read_states_user_id ON party_read_states (user_id);
CREATE INDEX idx_party_read_states_last_read_message_id ON party_read_states (last_read_message_id);

-- +migrate Down
DROP TRIGGER IF EXISTS trg_party_read_states_set_updated_at ON party_read_states;
DROP INDEX IF EXISTS idx_party_read_states_last_read_message_id;
DROP INDEX IF EXISTS idx_party_read_states_user_id;
DROP TABLE IF EXISTS party_read_states;
