# 実行計画: backend user tags

User プロフィールに付与する「食べ物タグ」「トピックタグ」機能を backend 側で実装するための計画。
仕様の正本は対応する design doc に置き、本書は可動部（進捗、未確定、実施手順、検証）に集中する。

- 対応する design doc: [`../../../backend/docs/user-tags.md`](../../../backend/docs/user-tags.md)
- 親 issue: なし（必要に応じて本 plan 起点で issue を起こす）

## 目的

- backend に「food / topic 2 カテゴリーのユーザータグ」を持たせ、自分プロフィール編集で選択保存できるようにする
- グローバル tag マスタを backend 内で管理し、選択肢取得 API を提供する
- 将来の ml 連携や他人プロフィール表示に拡張できる domain / 契約を確定する

## 対象範囲

- `backend/src/domain/community/` への tag 関連 model / repository interface 追加
- `backend/src/domain/community/model/user.go` の aggregate 拡張（tag 保持 + `ReplaceTags`）
- `backend/src/infrastructure/community/` への `PostgresTagRepository` 追加と `PostgresUserRepository` 改修
- `backend/src/usecase/list_tags.go` 新設、`update_my_profile.go` の入力拡張と検証追加
- `backend/src/handler/tag.go` 新設、`user.go` の `UpdateMyProfile` 拡張、error mapping 追加
- `backend/src/route/route.go` への DI wiring 追加
- `backend/migrations/` に `tags` / `user_tags` テーブル追加
- `backend/seeder/` に初期 tag マスタ投入 sql 追加
- `proto/public/community/v1/tag.proto` 新設、`user.proto` の `UpdateMyProfileRequest` 拡張
- `backend/gen/` の再生成
- `backend/http/tags.http` を新設して動作確認用 sample request を整備

## スコープ外

- `GetUserProfile` レスポンスへの tag 同梱（mobile 側の他人プロフィール表示は別 issue）
- ml への tag 連携（`proto/internal/` 拡張、特徴量化）
- admin による tag マスタ CRUD API と admin-web 画面
- mobile 側の UI / state / DTO 実装（mobile 担当の別 issue）
- tag の i18n、アイコン / 色など装飾情報
- 既存 `name` / `bio` 更新ロジックの挙動変更

## 前提

- 仕様の正本は `backend/docs/user-tags.md`
- backend は `domain` / `usecase` / `handler` / `infrastructure` の 4 層構造で、依存方向は外側 → 内側のみ
- 既存 value object と entity の実装スタイル（private field + getter、`validateStringLength`、コンストラクタで不変条件を保証）に揃える
- カテゴリーごとの最大 5 件は domain 層で保証する。DB 単独では担保できない
- `UpdateMyProfileRequest` の tag 関連 field は「未送信 = 未更新 / 空 list = 全削除」を区別する。これを実現するため `optional TagIdList` のラッパーを使う
- `user_tags` には `category` 列を持たせず、`tag_id` 経由で `tags.category` を参照する
- マスタ削除は論理削除（`is_active = FALSE`）で行い、物理削除事故を防ぐため `ON DELETE RESTRICT`
- 認証は既存 `LoginUserIDResolver` 経由でログインユーザー id を解決する。tag 編集権限は「自分の user に対してのみ」とする

## issue 対応範囲

親 issue は未作成。本 plan を 1 つの単位として起こすか、PR 単位で子 issue 化するかは要検討。

### 想定する PR 分割

レビュアビリティ重視で 3 PR に分ける案。

1. **PR1: 基盤** — proto は触らない範囲。`tags` / `user_tags` migration、初期 seeder、tag 系 value object / entity / errors / `TagRepository` interface / `PostgresTagRepository` 実装、関連 unit test。`User` aggregate には触らない
2. **PR2: API** — `tag.proto` 追加、proto generate、`ListTagsUseCase`、`TagHandler`、`route.go` 配線、`http/tags.http`、handler / usecase test
3. **PR3: User 連携** — `User` aggregate 拡張、`PostgresUserRepository` の tx 内 user_tags replace、`user.proto` の `UpdateMyProfileRequest` 拡張、`UpdateMyProfileUseCase` の tag 検証、`UserHandler` の error mapping、handler / usecase test

## 実施ステップ

1. design doc `backend/docs/user-tags.md` をレビューする
2. PR1 を着手する
   1. `migrations/<ts>-create-tags.sql` と `migrations/<ts>-create-user-tags.sql` を追加し、ローカル DB に適用できることを確認する
   2. `seeder/<ts>-seed-tags.sql` で初期 food / topic マスタを投入する
   3. `domain/community/model/` に `tag_category.go` / `tag_id.go` / `tag_name.go` / `tag.go` / `errors.go` 追記を入れる
   4. `domain/community/repository/tag_repository.go` を追加する
   5. `infrastructure/community/postgres_tag_repository.go` を追加する
   6. domain と infrastructure の test を追加する
3. PR2 を着手する
   1. `proto/public/community/v1/tag.proto` を新設する
   2. `make` などで `backend/gen/` を再生成する
   3. `usecase/list_tags.go` と handler `handler/tag.go` を追加する
   4. `route/route.go` に DI 配線を追加する
   5. `http/tags.http` で sample request を用意する
   6. unit test と動作確認を行う
4. PR3 を着手する
   1. `domain/community/model/user.go` に `foodTagIDs` / `topicTagIDs` と `ReplaceTags` を追加する
   2. `infrastructure/community/postgres_user_repository.go` の `FindByID` / `Save` を改修し、`Save` を tx 化して user_tags を replace する
   3. `proto/public/community/v1/user.proto` に `TagIdList` と `UpdateMyProfileRequest.food_tag_ids` / `topic_tag_ids` を追加し generate する
   4. `usecase/update_my_profile.go` の入力に tag を加え、`TagRepository.FindByIDs` で存在 / category を検証してから `User.ReplaceTags` を呼ぶ
   5. `handler/user.go` の `UpdateMyProfile` で proto → input 変換と error mapping を追加する
   6. handler / usecase / domain の test を追加する
5. 完了後、本 plan を `docs/exec-plans/completed/` に移動する

## 検証観点

### 自動テスト

- domain unit test
  - `TagCategory` / `TagName` の入力検証
  - `User.ReplaceTags` がカテゴリーごと 5 件まで、重複なし、inactive で拒否
- infrastructure test（既存テスト方式に揃える）
  - `PostgresTagRepository.FindActive` が `is_active=true` のみ、`display_order` 順、category filter 動作
  - `PostgresTagRepository.FindByIDs` で部分一致が返る
  - `PostgresUserRepository.Save` が tx 内で user_tags を全置換できる
- usecase test
  - `ListTagsUseCase` が repository の戻り値をそのまま返す
  - `UpdateMyProfileUseCase` で tag 未送信 / 空 list / 未知 id / category 不整合の各分岐が期待通り
- handler test
  - `ListTags` の proto レスポンス形
  - `UpdateMyProfile` の error code が `InvalidArgument` / `FailedPrecondition` / `Internal` に正しく分かれる

### 手動 / 結合確認

- `http/tags.http` で `ListTags` の応答を確認する
- `http/buddy.http` などに倣い、`UpdateMyProfile` で食 5 件 / トピック 5 件まで保存できる sample を流す
- DB 上で `user_tags` の更新がカテゴリー別に独立して動くことを目視確認する
- `is_active = FALSE` にしたマスタが `ListTags` に出ないこと、既存 `user_tags` は維持されることを確認する

## 決定事項

- issue / PR 起票は本 plan のスコープ外。実装担当が個別に行う
- 初期 tag マスタの語彙はチームで別途議論する。本実装では seeder に **数件の例示** をコメント付きで置き、本番投入前に上書きする前提とする
- `display_order` の admin 編集化は **行わない**。当面 seeder 直書き運用で十分
- ml 連携は **ml 側が DB を直接 SQL で読む方式**で進める。よって backend 側で proto / RPC 拡張は不要

## 未確定事項

- mobile 側の編集 UI 仕様（候補表示順、検索 / 絞り込みの有無）。mobile 側 design doc が起こされるまでは backend 契約のみ確定で進める

## PR2 詳細

PR1 が merge された後の作業範囲。`User` aggregate には触らず、`ListTags` API 提供だけに集中する。PR3 は PR2 merge 後の独立 PR として stack させる。

### 追加 / 変更ファイル

#### 新規

- `proto/public/community/v1/tag.proto` — `Tag` / `TagCategory` enum / `TagService.ListTags`
- `backend/src/usecase/list_tags.go` — `ListTagsUseCase` interface と impl
- `backend/src/usecase/list_tags_test.go`
- `backend/src/handler/tag.go` — `TagHandler` (proto ⇄ usecase 変換 + error mapping)
- `backend/src/handler/tag_test.go`
- `backend/http/tags.http` — sample request

#### 改修

- `backend/src/route/route.go` — `TagRepository` / `ListTagsUseCase` / `TagHandler` の DI と path 追加

#### 自動生成（手書きしない / `make gen public` 経由で更新する）

- `backend/gen/public/community/v1/tag.pb.go`
- `backend/gen/public/community/v1/communityv1connect/tag.connect.go`
- `mobile/lib/data/service/connect/generated/public/community/v1/tag_*.dart`

### proto 設計の決定事項

- `TagCategory` enum
  - `TAG_CATEGORY_UNSPECIFIED = 0`（proto3 慣習）
  - `TAG_CATEGORY_FOOD = 1`
  - `TAG_CATEGORY_TOPIC = 2`
- `Tag` message
  - `string id = 1` / `TagCategory category = 2` / `string name = 3`
  - `is_active` は公開しない（`ListTags` は active のみ返す前提のため client が知る必要なし）
- `ListTagsRequest`
  - `optional TagCategory category = 1`（未指定または UNSPECIFIED は「全カテゴリー」扱い）
- `ListTagsResponse`
  - `repeated Tag tags = 1`
- service path: `/public.community.v1.TagService/ListTags`

### 認証要否

- `ListTags` は **認証必須**（社内ユーザーのみ tag を見せる前提）
- `loginUserIDResolver.Resolve(req.Header())` で 401 を返す（既存 `UserHandler` と同じパターン）
- ただし login user id は usecase に渡さない（誰が呼んでも返り値は同一）

### usecase signature（暫定）

```go
type ListTagsInput struct {
    Category *communitymodel.TagCategory // nil = 全カテゴリー
}

type ListTagsOutput struct {
    Tags []*communitymodel.Tag
}

type ListTagsUseCase interface {
    Execute(ctx context.Context, input ListTagsInput) (*ListTagsOutput, error)
}
```

実装は PR1 で追加した `TagRepository.FindActive(ctx, *TagCategory)` を呼ぶだけの薄い usecase。

### error mapping（handler）

`ListTags` で起こりうる error は基本 `Internal` のみ。`InvalidArgument` は category enum 値の変換失敗時に限定する。

| 発生 error | Connect Code |
|---|---|
| `ErrInvalidTagCategory`（proto enum → VO 変換失敗） | `InvalidArgument` |
| 認証 header 無効 / login user id resolve 失敗 | `Unauthenticated` |
| repository / その他 | `Internal` |

### route.go の差分

User Service の配線直後に下記を挿入する想定。

```go
tagRepository := communityinfra.NewPostgresTagRepository(db)
listTagsUseCase := usecase.NewListTagsUseCase(tagRepository)
tagHandler := handler.NewTagHandler(listTagsUseCase, loginUserIDResolver)
tagPath, tagConnectHandler := communityv1connect.NewTagServiceHandler(tagHandler)
e.Any(tagPath+"*", echo.WrapHandler(tagConnectHandler))
```

`loginUserIDResolver` は User Service 配線で既に作っているので使い回す。

### test 観点

#### usecase test (`list_tags_test.go`)

- `Category == nil` → `repository.FindActive(ctx, nil)` が呼ばれる
- `Category` 指定 → `repository.FindActive(ctx, &category)` が呼ばれる
- repository が error → そのまま伝播
- repository が空配列 → `output.Tags` は空配列（`nil` にしない）

#### handler test (`handler/tag_test.go`)

- proto `category = UNSPECIFIED` または未送信 → usecase input.Category = nil
- proto `category = FOOD` → usecase input.Category = `&FoodCategory`
- 認証 header 無し → `Unauthenticated`
- usecase が internal error → `Internal`
- 正常系: domain `Tag` が proto `Tag` に正しく mapping される（特に category enum 変換）

### http sample（`http/tags.http` に置く想定）

```
@baseUrl = http://localhost:8080
@user1BearerToken = REPLACE_WITH_JWT_SUB_33333333-3333-3333-3333-333333333331

### ListTags 全カテゴリー
POST {{baseUrl}}/public.community.v1.TagService/ListTags
Content-Type: application/connect+json
Connect-Protocol-Version: 1
Authorization: Bearer {{user1BearerToken}}

{}

### ListTags food のみ
POST {{baseUrl}}/public.community.v1.TagService/ListTags
Content-Type: application/connect+json
Connect-Protocol-Version: 1
Authorization: Bearer {{user1BearerToken}}

{
  "category": "TAG_CATEGORY_FOOD"
}
```

### 検証コマンド

```bash
make gen public                                         # backend + mobile 生成物更新

cd backend
go build ./...
go test ./src/usecase/... ./src/handler/...
```

ローカル DB 適用は PR2 ではスキーマ変更が無いため不要。`tools/sql-migrate` のビルド issue が解消していなくても本 PR はブロックされない。

### 既知の懸念 / 判断ポイント

- `TagCategory` の domain ⇄ proto 変換ヘルパーを VO 側に置くか、handler 内の private helper にするか。既存 `Email` / `UserName` 等は VO 側で完結させているので **VO 側に method を追加する方針** で揃える
- `ListTags` のレスポンスソート順は backend で固定しない（design doc 通り mobile 側で並べる）。test でも順序を固定 assert しない
- mobile 側生成物は本 PR に含めるが、mobile 側の手書きコード（feature 実装）は触らない。mobile 担当の追従は別 issue

## 進捗メモ

- 2026-04-26: design doc `backend/docs/user-tags.md` と本 exec plan を新設。実装は未着手
- 2026-04-26: 未確定事項を整理し、PR1 (基盤: migration / seeder / domain / infra) に着手
- 2026-04-27: PR1 完了。`tags` / `user_tags` migration、初期 seeder、tag 系 value object / entity / errors / `TagRepository` interface / `PostgresTagRepository` 実装と関連 unit test を入れた。`is_active` は将来の退役運用のため当面残す決定。続けて PR2（ListTags API）に着手予定。PR3 は PR2 merge 後の独立 PR として stack させる方針
