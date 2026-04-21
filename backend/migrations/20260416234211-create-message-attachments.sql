-- +migrate Up
CREATE TABLE message_attachments (
    id UUID PRIMARY KEY,
    message_id UUID NOT NULL,
    mime_type TEXT NOT NULL,
    path TEXT NOT NULL,
    original_name TEXT NOT NULL,
    file_size_bytes INTEGER NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_message_attachments_message
        FOREIGN KEY (message_id) REFERENCES messages(id)
        ON DELETE CASCADE
);

CREATE TRIGGER trg_message_attachments_set_updated_at
BEFORE UPDATE ON message_attachments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_message_attachments_message_id ON message_attachments (message_id);

-- +migrate Down
DROP TRIGGER IF EXISTS trg_message_attachments_set_updated_at ON message_attachments;
DROP INDEX IF EXISTS idx_message_attachments_message_id;
DROP TABLE IF EXISTS message_attachments;
