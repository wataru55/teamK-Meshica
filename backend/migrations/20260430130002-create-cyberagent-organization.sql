-- +migrate Up
INSERT INTO organizations (id, name, domain)
VALUES (
    '0196528e-a1e3-7b6c-8c4d-2f8a9b7c6d5e',
    'サイバーエージェント',
    'cyberagent.co.jp'
)
ON CONFLICT (id) DO NOTHING;

-- +migrate Down
DELETE FROM organizations
WHERE id = '0196528e-a1e3-7b6c-8c4d-2f8a9b7c6d5e';
