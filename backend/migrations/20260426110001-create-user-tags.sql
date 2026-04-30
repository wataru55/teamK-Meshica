-- +migrate Up
CREATE TABLE user_tags (
    user_id UUID NOT NULL,
    tag_id UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, tag_id),
    CONSTRAINT fk_user_tags_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_user_tags_tag
        FOREIGN KEY (tag_id) REFERENCES tags(id)
        ON DELETE RESTRICT
);

CREATE INDEX idx_user_tags_tag_id ON user_tags (tag_id);

-- +migrate Down
DROP INDEX IF EXISTS idx_user_tags_tag_id;
DROP TABLE IF EXISTS user_tags;
