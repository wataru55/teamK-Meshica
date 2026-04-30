# バディ招待コード / QR 登録仕様

この文書は、バディ登録を招待コードまたは QR コードで行うための backend 観点仕様をまとめる。

## 目的

- Flutter が相手の `user_id` を直接扱わずにバディ登録できるようにする。
- 6 桁コード入力と QR コード読み取りを同じ backend API に集約する。
- 既存の `CreateBuddyUseCase` にあるバディ登録ルールを再利用する。

## 方針

QR コードには `user_id` ではなく、短命の招待コードだけを含める。

```text
8A2F93
```

Flutter は QR の読み取り結果を `code` として扱う。手入力の場合も同じ `code` を使う。
backend は Bearer token から操作ユーザーを解決し、`code` から招待元ユーザーを解決してバディ登録する。

## Proto 契約

既存の `CreateBuddy` は、`buddy_user_id` を直接受け取る API である。
招待コード / QR 登録では、以下の RPC を追加する。

```proto
service MatchmakingService {
  rpc GetMyBuddyInviteCode(GetMyBuddyInviteCodeRequest) returns (GetMyBuddyInviteCodeResponse);
  rpc CreateBuddyByInviteCode(CreateBuddyByInviteCodeRequest) returns (CreateBuddyByInviteCodeResponse);
}

message GetMyBuddyInviteCodeRequest {}

message GetMyBuddyInviteCodeResponse {
  // 6桁のコード、QRにも使用
  string code = 1;
  // この招待コードが利用可能な期限。
  google.protobuf.Timestamp expires_at = 2;
}

message CreateBuddyByInviteCodeRequest {
  string code = 1;
}

message CreateBuddyByInviteCodeResponse {
  Buddy buddy = 1;
}
```

既存の `Buddy` はそのまま利用する。

```proto
message Buddy {
  string buddy_id = 1;
  string buddy_user_id = 2;
}
```

## 処理フロー

### 招待コード表示

1. ユーザー A がバディ登録画面を開く。
2. Flutter が `GetMyBuddyInviteCode` を呼ぶ。
3. backend handler が `Authorization: Bearer ...` からユーザー A の user id を解決する。
4. backend がユーザー A 用の未期限切れ招待コードを探す。
5. 再利用可能なコードがなければ、新しい招待コードを発行して保存する。
6. backend が `code`, `expires_at` を返す。
7. Flutter が 6 桁コードと QR コードを表示する。

### 招待コードの更新タイミング

`code` は `GetMyBuddyInviteCode` の呼び出し時に backend が管理する。

- 未期限切れ、未使用、同一ユーザー所有の招待コードが存在する場合は、その `code` を再利用する。
- 有効な招待コードが存在しない場合は、新しい `code` を発行する。
- `expires_at` を過ぎた招待コードは利用不可とし、次回の `GetMyBuddyInviteCode` で新しい `code` を発行する。
- `CreateBuddyByInviteCode` でバディ作成に成功した場合、その `code` は使用済みにする。
- 使用済みコードは再利用しない。バディ解除後に再度バディ登録画面を開いた場合は、新しい `code` を発行する。

MVP では期限内に同じ招待コードを表示する UX を優先し、`code` は平文で保存する。
平文保存のリスクは短い有効期限、成功時の `consumed_at` 更新、ログに code を出さない運用で抑える。

Flutter は `expires_at` を見て画面上の期限切れ表示や再取得 UI を出してよいが、最終的な期限判定は backend が行う。

### 招待コード利用

1. ユーザー B が QR をスキャンする、または 6 桁コードを入力する。
2. Flutter が `CreateBuddyByInviteCode(code)` を呼ぶ。
3. backend handler が Bearer token からユーザー B の user id を解決する。
4. backend が `code` を正規化し、有効な招待を検索する。
5. backend が招待元ユーザー A の user id を取得する。
6. backend が自己招待でないことを確認する。
7. backend が既存の `CreateBuddyUseCase` に、ユーザー B を `MyUserID`、ユーザー A を `BuddyUserID` として渡す。
8. `CreateBuddyUseCase` が相手ユーザー存在確認、waiting 状態確認、既存バディ確認を行う。
9. backend がバディを作成し、`Buddy` を返す。
10. Flutter が成功状態を表示する。

## Flutter の責務

- バディ登録画面を表示する。
- `GetMyBuddyInviteCode` を呼び、返却された `code` を表示する。
- `code` をそのまま QR コードとして描画する。
- カメラで QR コードを読み取る。
- 手入力された 6 桁コードを受け取る。
- QR または手入力から得た `code` で `CreateBuddyByInviteCode` を呼ぶ。
- 成功時にバディ登録済み状態へ更新する。
- Connect error code をユーザー向け文言へ変換する。

Flutter は以下を行わない。

- QR コード内に `user_id` を直接入れる。
- `user_id` から相手ユーザーを確定する。
- コードの有効期限や利用可否を最終判定する。
- waiting 中かどうか、既存バディがあるかどうかの業務判定を行う。

## Go backend の責務

### `GetMyBuddyInviteCode`

- Bearer token から login user id を解決する。
- login user 用の招待コードを発行または再利用する。
- `code -> owner_user_id` の対応を保存する。
- `code`, `expires_at` を返す。

### `CreateBuddyByInviteCode`

- Bearer token から login user id を解決する。
- `code` の空文字、形式、期限切れ、存在有無を検証する。
- `code` から招待元 user id を解決する。
- 自分自身のコードでないことを検証する。
- 既存の `CreateBuddyUseCase` を呼び出してバディ登録する。
- usecase/domain の error を Connect error に変換して返す。

## 永続化

追加テーブル案:

```text
buddy_invites
- id
- code
- owner_user_id
- expires_at
- consumed_at
- created_at
- updated_at
```

MVP では平文 `code` を保存する。
本番運用でより強い秘匿が必要になった場合は、検索用 hash と再表示用 encrypted code の併用を再検討する。

Repository 案:

```go
type BuddyInviteRepository interface {
    FindByCode(ctx context.Context, code string) (*BuddyInvite, error)
    FindReusableByOwnerUserID(ctx context.Context, userID UserID) (*BuddyInvite, error)
    Create(ctx context.Context, invite *BuddyInvite) error
    Consume(ctx context.Context, inviteID BuddyInviteID) error
}
```

MVP では `consumed_at` を後回しにできるが、使い回しを禁止する場合は作成成功後に consume する。

## エラー方針

| 条件 | Connect code | Flutter 表示例 |
| --- | --- | --- |
| code が空 | `InvalidArgument` | コードを入力してください |
| code 形式不正 | `InvalidArgument` | コードを確認してください |
| code 不存在 | `InvalidArgument` | コードを確認してください |
| code 期限切れ | `FailedPrecondition` | このコードは利用できません |
| 自分自身の code | `InvalidArgument` | 自分のコードは利用できません |
| どちらかが waiting 中 | `FailedPrecondition` | マッチング待機中はバディを変更できません |
| どちらかが既にバディあり | `AlreadyExists` | すでにバディが登録されています |
| DB 障害 | `Internal` | 時間をおいて再度お試しください |

存在しないコードと形式不正は、コード探索を難しくするため同じユーザー向け表示に寄せる。

## セキュリティ / 運用

- 招待コードには有効期限を設ける。例: 5 分から 30 分。
- 6 桁コードは推測されやすいため、試行回数制限を検討する。
- MVP では `code` を平文保存するため、アプリログや監査ログに code を出さない。
- QR には `code` のみを入れる。最終的な信頼判断は backend で行う。
- 招待コードの発行、利用、失敗は監査しやすい粒度でログに残す。

## 既存実装との関係

- `CreateBuddy` は bearer token から自分を解決し、request の `buddy_user_id` とバディを作る既存 API。
- `CreateBuddyByInviteCode` は `code` を `buddy_user_id` に解決する adapter として設計する。
- バディ作成の業務ルールは既存の `CreateBuddyUseCase` に寄せ、招待コード用の重複実装を避ける。
- `StartMatchmakingV2` でバディが同じ party に入る処理とは別責務である。この文書は「バディ関係を作るまで」を扱う。

## 非対象

- Flutter の画面実装。
- QR コード描画ライブラリの選定。
- カメラ権限や QR 読み取り UI の詳細。
- ML 側の buddy group 処理。
- バディ登録後の通知仕様。
