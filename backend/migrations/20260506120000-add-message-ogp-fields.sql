-- +migrate Up
ALTER TABLE messages
    ADD COLUMN ogp_image_url TEXT,
    ADD COLUMN ogp_image_description TEXT;

-- +migrate Down
ALTER TABLE messages
    DROP COLUMN IF EXISTS ogp_image_description,
    DROP COLUMN IF EXISTS ogp_image_url;
