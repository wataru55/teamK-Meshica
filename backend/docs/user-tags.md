# User Tags（backend 観点）

backend 観点で User プロフィールに付与する「タグ」を定義するドキュメントです。
仕様の正本は本書とし、進捗・実施手順・未確定事項は対応する exec plan に分離します。

- Status: Draft
- 関連 issue: なし（本 design doc 起点で必要に応じて issue を起こす）
- 対応する exec plan: [`../../docs/exec-plans/active/2026-04-26-backend-user-tags.md`](../../docs/exec-plans/active/2026-04-26-backend-user-tags.md)
- 関連 feature doc との責務分離:
  - mobile 側のプロフィール画面仕様は `../../mobile/docs/design-doc/profile.md` を正とする。本書は backend 契約と domain / DB の決定のみを扱う
  - matchmaking 仕様は `./matchmaking-mvp.md` の領分。tag を ml に渡す方針は本書で決めず、別 issue とする

## 1. このタスクの目的

- User プロフィールに任意の tag を付与できるようにする
- グローバル tag マスタを backend で管理し、自分のプロフィール編集時に選択して保存できる API を提供する
- 将来の ml 連携や mobile 側の他人プロフィール表示に拡張できる前提で、context / aggregate / 契約を確定する

## 2. 今回の担当領域

- `backend`

## 3. 今回編集してよい範囲

- `backend/` 配下
- 共有 `proto/public/community/v1/`（mobile も読む契約）
- `backend/migrations/` と `backend/seeder/`
- 他領域への依存が必要になった場合は、`backend/docs/` または exec plan に記録し、`mobile/` `ml/` は直接編集しない

## 4. 参照する共通 docs

- `../AGENTS.md`
- `../ARCHITECTURE.md`
- `./backend-architecture.md`
- `../../docs/MVP_SCOPE.md`
- `../../docs/PRODUCT_SENSE.md`
- `../../proto/public/community/v1/user.proto`

## 5. 今回扱う機能範囲

- `tags` マスタの永続化と読み取り
- 自分プロフィールへの tag 付与・更新（replace 方式）
- 自分プロフィール編集画面が選択肢を出すための `ListTags` API
- domain 層での不変条件保証（最大件数、重複不可、inactive user 拒否）

## 6. 主要ユースケース

mobile から見える操作と、それに対応する backend ユースケースを定義します。

| ユースケース | 入力 | 出力 | 失敗時の扱い |
|---|---|---|---|
| マスタ tag 一覧取得 | なし | `is_active=true` の tag 配列 | 内部エラーは `Internal` |
| 自分のプロフィール更新時に tag 上書き | `tag_ids?` | 更新後の `User` | 上限超過は `InvalidArgument`、未知 tag は `InvalidArgument`、inactive user は `FailedPrecondition` |

`UpdateMyProfile` の既存挙動（name / bio）は変更しない。tag 関連 field は **「未送信 = 未更新」「空 list = 全削除」を区別する** ため、optional のラッパーメッセージ経由で受け取る。

## 7. ドメインモデル

配置: `backend/src/domain/community/`

### Value Object

- `TagID`
  - `UserID` と同形（trim、255 文字以内）
- `TagName`
  - `validateStringLength` を流用し、1〜30 文字

### Entity

- `Tag`
  - field: `id TagID`, `name TagName`, `isActive bool`
  - private field + getter の既存スタイル

### Aggregate 拡張

- `User` aggregate に以下を追加
  - `tagIDs []TagID`
  - `NewUser` の引数末尾に `tagIDs []TagID` を追加（nil 可）
  - method `ReplaceTags(ids []TagID) error`
    - inactive user は `ErrInactiveUserTagUpdate`
    - `len(ids) > N` は `ErrTooManyUserTags`（上限値は MVP で確定）
    - 重複 id は `ErrDuplicateUserTag`
    - 「渡された id がマスタに存在するか」は usecase 側で検証してから本 method に渡す

### Repository interface

- 新規 `community/repository/tag_repository.go`
  - `FindActive(ctx) ([]*Tag, error)`
  - `FindByIDs(ctx, []TagID) ([]*Tag, error)`（usecase 側の存在検証用）
- 既存 `community/repository/user_repository.go`
  - `Save(ctx, *User) error` の責務に user_tags の replace を含める。tx 境界は infrastructure 実装側で閉じる
  - 必要なら `FindByID` の戻り値で tag id を含めて返す

### Errors

`community/model/errors.go` に追加。

- `ErrTagNotFound`
- `ErrTooManyUserTags`
- `ErrDuplicateUserTag`
- `ErrInactiveUserTagUpdate`

## 8. データモデル

`migrations/` に新規 sql を 2 本追加。日時は migration 命名規則の通し番号に揃える。

### `tags`

```sql
CREATE TABLE tags (
    id UUID PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TRIGGER trg_tags_set_updated_at BEFORE UPDATE ON tags
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
```

### `user_tags`

```sql
CREATE TABLE user_tags (
    user_id UUID NOT NULL,
    tag_id UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, tag_id),
    CONSTRAINT fk_user_tags_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_tags_tag  FOREIGN KEY (tag_id)  REFERENCES tags(id)  ON DELETE RESTRICT
);
CREATE INDEX idx_user_tags_tag_id ON user_tags (tag_id);
```

### 設計意図

- 上限件数は domain 層で保証する（DB 単独では不可能なため）
- マスタ削除は `is_active = FALSE` の論理削除で行う（`ON DELETE RESTRICT` で物理削除事故を防ぐ）
- 初期 tag マスタは `seeder/` に新規 sql を追加して投入する。固定 UUID で書く

## 9. API 契約

### 既存 proto の拡張: `proto/public/community/v1/user.proto`

```proto
message TagIdList {
  repeated string tag_ids = 1;
}

message UpdateMyProfileRequest {
  optional string name = 1;
  optional string bio = 2;
  optional TagIdList tag_ids = 3;
}
```

- field 番号は既存と衝突しないよう 3 を割り当てる
- `optional TagIdList` 包みにする理由は「未送信 = 未更新」「空 list = 全削除」を区別するため
- `UpdateMyProfileResponse.user` (`User`) の中に tag を含めるかは MVP では含めない（下記「11. 今回やらないこと」参照）

### 新規 proto: `proto/public/community/v1/tag.proto`

```proto
syntax = "proto3";
package public.community.v1;

message Tag {
  string id = 1;
  string name = 2;
}

service TagService {
  rpc ListTags(ListTagsRequest) returns (ListTagsResponse);
}

message ListTagsRequest {}

message ListTagsResponse {
  repeated Tag tags = 1;
}
```

### error mapping

handler 層で次のように Connect の error code に変換する。

- `ErrTagNotFound` / `ErrTooManyUserTags` / `ErrDuplicateUserTag` → `InvalidArgument`
- `ErrInactiveUserTagUpdate` → `FailedPrecondition`
- それ以外 → `Internal`

## 10. mobile / ml への依存と影響

### mobile

- 自分のプロフィール編集画面にタグ選択 UI を新設してもらう必要がある
- mobile は `ListTags` の結果から候補を出し、`UpdateMyProfile` の `tag_ids` に選択された id を詰めて送る
- 他人プロフィール画面に tag を出すかは MVP スコープ外（`GetUserProfile` で返さないため）
- 通知は本 design doc + 対応 exec plan を mobile 側に共有する形で行う。mobile 側の実装は別 issue とする

### ml

- ml は **DB を直接 SQL で読む方式** で tag を取得する（チームで合意済み）
- よって backend 側では `proto/internal/` 拡張や `CreateMatchesRequest` への tag 同梱は **行わない**
- backend は `tags` / `user_tags` のスキーマ互換を破る変更を行わないことが暗黙契約となる

## 11. 今回やらないこと

- `GetUserProfile` レスポンスに tag を含める（mobile の他人プロフィール表示は MVP 後）
- ml への tag push 連携（ml は DB 直読方式のため backend からの送信は不要）
- 管理者による tag マスタの CRUD API（`proto/public/admin/v1/admin.proto` 経由）
- admin-web への管理画面追加
- tag の i18n / localized name
- tag に紐づくアイコンや色情報
- backend 側での並び順制御（mobile 側でソートを行う前提）

## 12. 実装方針

backend のレイヤ構造（`domain` / `usecase` / `handler` / `infrastructure`）に以下を追加する。

### 追加ファイル

- domain
  - `backend/src/domain/community/model/tag_id.go`
  - `backend/src/domain/community/model/tag_name.go`
  - `backend/src/domain/community/model/tag.go`
  - `backend/src/domain/community/repository/tag_repository.go`
- infrastructure
  - `backend/src/infrastructure/community/postgres_tag_repository.go`
- usecase
  - `backend/src/usecase/list_tags.go`
- handler
  - `backend/src/handler/tag.go`
- migrations
  - `backend/migrations/<ts>-create-tags.sql`
  - `backend/migrations/<ts>-create-user-tags.sql`
- seeder
  - `backend/seeder/<ts>-seed-tags.sql`
- HTTP 確認
  - `backend/http/tags.http`

### 既存ファイルの改修

- `backend/src/domain/community/model/user.go`（aggregate に tag 追加、`ReplaceTags` 追加、`NewUser` 引数追加）
- `backend/src/domain/community/model/errors.go`（tag 関連 error 追加）
- `backend/src/infrastructure/community/postgres_user_repository.go`（`FindByID` で tag id を取得、`Save` で tx 内 user_tags replace）
- `backend/src/usecase/update_my_profile.go`（`UpdateMyProfileInput` 拡張、tag 検証）
- `backend/src/handler/user.go`（proto request → tag id 変換、error mapping 追加）
- `backend/src/route/route.go`（`TagRepository`、`ListTagsUseCase`、`TagHandler` の wiring）

### 不変条件の責務

| 不変条件 | 守る場所 |
|---|---|
| 文字列長（tag name 1〜30、user bio など既存と同様） | value object コンストラクタ |
| 上限件数 | `User.ReplaceTags` |
| 同一 user 内の tag id 重複なし | `User.ReplaceTags`（DB の PK でも担保） |
| inactive user の tag 更新拒否 | `User.ReplaceTags` |
| 渡された tag id がマスタに存在 | `UpdateMyProfileUseCase`（`TagRepository.FindByIDs` で確認） |
| user_tags と users の整合 | infrastructure の tx |

## 13. テスト観点

### domain 単体テスト

- `TagName`: 1〜30 文字を受け付け、それ以外は弾く
- `User.ReplaceTags`:
  - 上限件数以内なら OK
  - 上限超過で `ErrTooManyUserTags`
  - 重複 id で `ErrDuplicateUserTag`
  - inactive user で `ErrInactiveUserTagUpdate`

### infrastructure テスト（Postgres を使う既存テスト方式に揃える）

- `PostgresTagRepository.FindActive`:
  - `is_active=true` のみ返す
  - 並び順は backend で固定しない（mobile 側で必要なソートを行う）
- `PostgresTagRepository.FindByIDs`:
  - 部分一致でも見つかった分だけ返す
- `PostgresUserRepository.Save`:
  - tag 全削除 → 全置換 → 部分変更が同一 tx で成立する
  - tag 配列を空 slice にすると user_tags が空になる

### usecase テスト

- `ListTagsUseCase`: repository の戻り値をそのまま返す
- `UpdateMyProfileUseCase`:
  - 未送信 tag は触らない（既存値を保持）
  - 空 list は全削除
  - 未知 tag id は `ErrTagNotFound`
  - name / bio との同時更新が 1 tx で完結する

### handler テスト

- `TagHandler.ListTags`: proto に詰めて返る
- `UserHandler.UpdateMyProfile`:
  - `tag_ids` 未送信 → 既存値が消えない
  - `tag_ids = TagIdList{}` → 全削除になる
  - 上限超過 / 未知 id → `InvalidArgument`
  - inactive user → `FailedPrecondition`

## 14. 用語

- tag: User に付与する属性ラベル
- マスタ: グローバルに共有される tag 定義の集合（`tags` テーブル）
- 付与: User に tag を関連付ける操作（`user_tags` への INSERT）
