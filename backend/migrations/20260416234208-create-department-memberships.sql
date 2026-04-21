-- +migrate Up
CREATE TABLE department_memberships (
    department_id UUID NOT NULL,
    user_id UUID NOT NULL,
    title TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (department_id, user_id),
    CONSTRAINT fk_department_memberships_department
        FOREIGN KEY (department_id) REFERENCES departments(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_department_memberships_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE RESTRICT
);

CREATE TRIGGER trg_department_memberships_set_updated_at
BEFORE UPDATE ON department_memberships
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_department_memberships_user_id ON department_memberships (user_id);

-- +migrate Down
DROP TRIGGER IF EXISTS trg_department_memberships_set_updated_at ON department_memberships;
DROP INDEX IF EXISTS idx_department_memberships_user_id;
DROP TABLE IF EXISTS department_memberships;
