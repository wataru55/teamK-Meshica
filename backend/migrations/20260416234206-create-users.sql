-- +migrate Up
CREATE TABLE users (
    id UUID PRIMARY KEY,
    auth_id UUID NOT NULL UNIQUE,
    organization_id UUID NOT NULL,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    avatar_path TEXT,
    match_making_status TEXT NOT NULL CHECK (match_making_status IN ('none', 'waiting', 'matched')),
    is_system_admin BOOLEAN NOT NULL DEFAULT FALSE,
    is_organization_admin BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    bio TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_organization
        FOREIGN KEY (organization_id) REFERENCES organizations(id)
        ON DELETE RESTRICT
);

CREATE TRIGGER trg_users_set_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_users_organization_id ON users (organization_id);

-- +migrate Down
DROP TRIGGER IF EXISTS trg_users_set_updated_at ON users;
DROP INDEX IF EXISTS idx_users_organization_id;
DROP TABLE IF EXISTS users;
