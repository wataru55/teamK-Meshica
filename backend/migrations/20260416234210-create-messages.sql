-- +migrate Up
CREATE TABLE messages (
    id UUID PRIMARY KEY,
    party_id UUID NOT NULL,
    sender_id UUID NOT NULL,
    content TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_messages_party
        FOREIGN KEY (party_id) REFERENCES parties(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_messages_sender
        FOREIGN KEY (sender_id) REFERENCES users(id)
        ON DELETE RESTRICT
);

CREATE TRIGGER trg_messages_set_updated_at
BEFORE UPDATE ON messages
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_messages_party_id ON messages (party_id);
CREATE INDEX idx_messages_sender_id ON messages (sender_id);

-- +migrate Down
DROP TRIGGER IF EXISTS trg_messages_set_updated_at ON messages;
DROP INDEX IF EXISTS idx_messages_sender_id;
DROP INDEX IF EXISTS idx_messages_party_id;
DROP TABLE IF EXISTS messages;
