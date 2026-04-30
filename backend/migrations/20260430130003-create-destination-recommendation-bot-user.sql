-- +migrate Up
INSERT INTO organizations (
    id,
    name,
    domain
) VALUES (
    '11111111-1111-1111-1111-1111111111b0',
    'Meshica Bot',
    'bot.meshica.local'
) ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    domain = EXCLUDED.domain;

INSERT INTO users (
    id,
    auth_id,
    organization_id,
    name,
    email,
    match_making_status,
    is_system_admin,
    is_organization_admin,
    is_active
) VALUES (
    '00000000-0000-0000-0000-0000000000b0',
    'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaab0',
    '11111111-1111-1111-1111-1111111111b0',
    '目的地レコメンド Bot',
    'destination-recommendation-bot@bot.meshica.local',
    'none',
    FALSE,
    FALSE,
    TRUE
) ON CONFLICT (id) DO UPDATE SET
    auth_id = EXCLUDED.auth_id,
    organization_id = EXCLUDED.organization_id,
    name = EXCLUDED.name,
    email = EXCLUDED.email,
    match_making_status = EXCLUDED.match_making_status,
    is_system_admin = EXCLUDED.is_system_admin,
    is_organization_admin = EXCLUDED.is_organization_admin,
    is_active = EXCLUDED.is_active;

-- +migrate Down
DELETE FROM users
WHERE id = '00000000-0000-0000-0000-0000000000b0';

DELETE FROM organizations
WHERE id = '11111111-1111-1111-1111-1111111111b0';
