BEGIN;

INSERT INTO organizations (id, name, domain)
VALUES (
    '11111111-1111-1111-1111-111111111144',
    'Load Test Local Organization',
    'loadtest.local'
)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    domain = EXCLUDED.domain;

INSERT INTO users (
    id,
    auth_id,
    organization_id,
    name,
    email,
    avatar_path,
    location,
    match_making_status,
    is_system_admin,
    is_organization_admin,
    is_active,
    bio
)
SELECT
    ('44444444-4444-4444-4444-' || lpad(n::text, 12, '0'))::uuid AS id,
    ('55555555-5555-5555-5555-' || lpad(n::text, 12, '0'))::uuid AS auth_id,
    '11111111-1111-1111-1111-111111111144'::uuid AS organization_id,
    'Load Test User ' || lpad(n::text, 3, '0') AS name,
    'loadtest+' || lpad(n::text, 3, '0') || '@loadtest.local' AS email,
    NULL AS avatar_path,
    ST_GeogFromText('SRID=4326;POINT(139.767125 35.681236)') AS location,
    'none' AS match_making_status,
    FALSE AS is_system_admin,
    FALSE AS is_organization_admin,
    TRUE AS is_active,
    'Local load test user' AS bio
FROM generate_series(1, 500) AS n
ON CONFLICT (id) DO UPDATE SET
    auth_id = EXCLUDED.auth_id,
    organization_id = EXCLUDED.organization_id,
    name = EXCLUDED.name,
    email = EXCLUDED.email,
    avatar_path = EXCLUDED.avatar_path,
    location = EXCLUDED.location,
    match_making_status = 'none',
    is_system_admin = EXCLUDED.is_system_admin,
    is_organization_admin = EXCLUDED.is_organization_admin,
    is_active = EXCLUDED.is_active,
    bio = EXCLUDED.bio;

COMMIT;
