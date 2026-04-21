-- +migrate Up
INSERT INTO organizations (id, name, domain)
VALUES (
    '11111111-1111-1111-1111-111111111111',
    'サイバーエージェント',
    'cyberagent.co.jp'
);

INSERT INTO parties (id, status)
VALUES (
    '22222222-2222-2222-2222-222222222221',
    'active'
);

INSERT INTO users (
    id,
    auth_id,
    organization_id,
    name,
    email,
    avatar_path,
    match_making_status,
    is_system_admin,
    is_organization_admin,
    is_active,
    bio
)
VALUES
    (
        '33333333-3333-3333-3333-333333333331',
        'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1',
        '11111111-1111-1111-1111-111111111111',
        '田中 太郎',
        'taro.tanaka@cyberagent.co.jp',
        '/avatars/taro-tanaka.png',
        'matched',
        TRUE,
        TRUE,
        TRUE,
        'バックエンドを担当しています。'
    ),
    (
        '33333333-3333-3333-3333-333333333332',
        'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2',
        '11111111-1111-1111-1111-111111111111',
        '佐藤 花子',
        'hanako.sato@cyberagent.co.jp',
        '/avatars/hanako-sato.png',
        'matched',
        FALSE,
        FALSE,
        TRUE,
        'モバイルアプリを担当しています。'
    ),
    (
        '33333333-3333-3333-3333-333333333333',
        'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3',
        '11111111-1111-1111-1111-111111111111',
        '鈴木 次郎',
        'jiro.suzuki@cyberagent.co.jp',
        NULL,
        'waiting',
        FALSE,
        FALSE,
        TRUE,
        NULL
    );

INSERT INTO departments (
    id,
    organization_id,
    name,
    parent_id,
    display_order
)
VALUES
    (
        '44444444-4444-4444-4444-444444444441',
        '11111111-1111-1111-1111-111111111111',
        '開発本部',
        NULL,
        1
    ),
    (
        '44444444-4444-4444-4444-444444444442',
        '11111111-1111-1111-1111-111111111111',
        'AI事業部',
        '44444444-4444-4444-4444-444444444441',
        2
    );

INSERT INTO department_memberships (
    department_id,
    user_id,
    title
)
VALUES
    (
        '44444444-4444-4444-4444-444444444441',
        '33333333-3333-3333-3333-333333333331',
        'Tech Lead'
    ),
    (
        '44444444-4444-4444-4444-444444444442',
        '33333333-3333-3333-3333-333333333332',
        'iOS Engineer'
    ),
    (
        '44444444-4444-4444-4444-444444444442',
        '33333333-3333-3333-3333-333333333333',
        NULL
    );

INSERT INTO party_memberships (
    party_id,
    user_id
)
VALUES
    (
        '22222222-2222-2222-2222-222222222221',
        '33333333-3333-3333-3333-333333333331'
    ),
    (
        '22222222-2222-2222-2222-222222222221',
        '33333333-3333-3333-3333-333333333332'
    );

INSERT INTO messages (
    id,
    party_id,
    sender_id,
    content
)
VALUES
    (
        '55555555-5555-5555-5555-555555555551',
        '22222222-2222-2222-2222-222222222221',
        '33333333-3333-3333-3333-333333333331',
        'こんにちは、ランチ行きませんか？'
    ),
    (
        '55555555-5555-5555-5555-555555555552',
        '22222222-2222-2222-2222-222222222221',
        '33333333-3333-3333-3333-333333333332',
        'ぜひ行きましょう！'
    );

INSERT INTO message_attachments (
    id,
    message_id,
    mime_type,
    path,
    original_name,
    file_size_bytes
)
VALUES (
    '66666666-6666-6666-6666-666666666661',
    '55555555-5555-5555-5555-555555555551',
    'image/png',
    '/attachments/lunch-plan.png',
    'lunch-plan.png',
    204800
);

INSERT INTO party_read_states (
    party_id,
    user_id,
    last_read_message_id
)
VALUES (
    '22222222-2222-2222-2222-222222222221',
    '33333333-3333-3333-3333-333333333332',
    '55555555-5555-5555-5555-555555555552'
);

-- +migrate Down
DELETE FROM party_read_states
WHERE party_id = '22222222-2222-2222-2222-222222222221'
  AND user_id = '33333333-3333-3333-3333-333333333332';

DELETE FROM message_attachments
WHERE id = '66666666-6666-6666-6666-666666666661';

DELETE FROM messages
WHERE id IN (
    '55555555-5555-5555-5555-555555555551',
    '55555555-5555-5555-5555-555555555552'
);

DELETE FROM party_memberships
WHERE party_id = '22222222-2222-2222-2222-222222222221'
  AND user_id IN (
      '33333333-3333-3333-3333-333333333331',
      '33333333-3333-3333-3333-333333333332'
  );

DELETE FROM department_memberships
WHERE (department_id, user_id) IN (
    ('44444444-4444-4444-4444-444444444441', '33333333-3333-3333-3333-333333333331'),
    ('44444444-4444-4444-4444-444444444442', '33333333-3333-3333-3333-333333333332'),
    ('44444444-4444-4444-4444-444444444442', '33333333-3333-3333-3333-333333333333')
);

DELETE FROM departments
WHERE id IN (
    '44444444-4444-4444-4444-444444444441',
    '44444444-4444-4444-4444-444444444442'
);

DELETE FROM users
WHERE id IN (
    '33333333-3333-3333-3333-333333333331',
    '33333333-3333-3333-3333-333333333332',
    '33333333-3333-3333-3333-333333333333'
);

DELETE FROM parties
WHERE id = '22222222-2222-2222-2222-222222222221';

DELETE FROM organizations
WHERE id = '11111111-1111-1111-1111-111111111111';
