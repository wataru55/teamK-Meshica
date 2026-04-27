-- +migrate Up
ALTER TABLE buddy_invites ADD COLUMN code TEXT;

-- Existing hash-only invites cannot be shown again because the raw code is unrecoverable.
DELETE FROM buddy_invites
WHERE code IS NULL;

ALTER TABLE buddy_invites ALTER COLUMN code SET NOT NULL;
DROP INDEX IF EXISTS idx_buddy_invites_code_hash;
ALTER TABLE buddy_invites DROP COLUMN IF EXISTS code_hash;
CREATE INDEX idx_buddy_invites_code ON buddy_invites (code);

-- +migrate Down
ALTER TABLE buddy_invites ADD COLUMN code_hash TEXT;
UPDATE buddy_invites
SET code_hash = code
WHERE code_hash IS NULL;
ALTER TABLE buddy_invites ALTER COLUMN code_hash SET NOT NULL;
DROP INDEX IF EXISTS idx_buddy_invites_code;
ALTER TABLE buddy_invites DROP COLUMN IF EXISTS code;
CREATE INDEX idx_buddy_invites_code_hash ON buddy_invites (code_hash);
