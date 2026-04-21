-- +migrate Up
CREATE TABLE departments (
    id UUID PRIMARY KEY,
    organization_id UUID NOT NULL,
    name TEXT NOT NULL,
    parent_id UUID,
    display_order INTEGER NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_departments_organization
        FOREIGN KEY (organization_id) REFERENCES organizations(id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_departments_parent
        FOREIGN KEY (parent_id) REFERENCES departments(id)
        ON DELETE RESTRICT
);

CREATE TRIGGER trg_departments_set_updated_at
BEFORE UPDATE ON departments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_departments_organization_id ON departments (organization_id);
CREATE INDEX idx_departments_parent_id ON departments (parent_id);

-- +migrate Down
DROP TRIGGER IF EXISTS trg_departments_set_updated_at ON departments;
DROP INDEX IF EXISTS idx_departments_parent_id;
DROP INDEX IF EXISTS idx_departments_organization_id;
DROP TABLE IF EXISTS departments;
