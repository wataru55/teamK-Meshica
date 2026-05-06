# backend docs

このディレクトリには、backend 領域の永続的な知識を置きます。

機能ごとの design doc は `design-doc/` 配下に置きます。

## 置くべき内容

- API 契約
- ドメイン境界
- 認証・セッションルール
- failure mode
- `mobile` / `ml` との契約
- `matchmaking-mvp.md` のような機能別テンプレート
- `start-matchmaking-realistic-plan.md` のような実装計画

## 機能ごとの design doc

| ファイル | 用途 |
| --- | --- |
| `design-doc/start-login.md` | `IdentityService.StartLogin` の backend 観点仕様 |
| `design-doc/buddy-invite.md` | 招待コード / QR によるバディ登録の backend 観点仕様 |
| `design-doc/buddy-location-validation.md` | バディ招待 API の位置情報保存、2km 圏内 validation、失敗通知方針 |
| `design-doc/avatar-direct-upload.md` | S3 presigned POST による avatar 直接アップロードの backend 観点仕様 |
| `design-doc/destination-recommendation-domain-model.md` | 目的地レコメンドの backend domain model 設計方針 |
| `design-doc/topic-recommendation-domain-model.md` | トピックレコメンドの backend domain model 設計方針 |
| `design-doc/matchmaking-status-reset-after-match.md` | マッチ成立後に user の matchmaking status を `none` に戻す仕様変更 |
| `design-doc/cancel-matchmaking-stream-close.md` | `CancelMatchmaking` 後に Start stream を閉じるための調査と対応方針 |
| `design-doc/matchmaking-organization-batching.md` | match worker が organization ごとに waiting candidates を分割する仕様 |
| `design-doc/matchmaking-status-cache.md` | Redis/Valkey を read cache として使い matchmaking status / StartMatchmakingV2 watch の Aurora read を減らす設計 |
| `design-doc/backend-otel-api-instrumentation.md` | Go API の主要 RPC に対する OpenTelemetry 計装範囲と未計装箇所の整理 |

## MVP 機能に対する backend の責務

### ログイン

- `StartLogin` で認証方式を決定し、Cognito の認可 URL を返す
- `SyncIdentity` で Cognito の Access Token を検証し、app user と紐づける
- 失敗時は情報漏えいを防ぐメッセージ方針を取る

### マッチメイキング

- 参加対象ユーザーを受け取り、完全ランダムでグループを作る
- 将来 `ml` に置き換えやすいよう、入出力契約を明示する

### チャット機能

- マッチ成立後にチャットルームを作る
- メッセージの保存、取得、権限制御を定義する
