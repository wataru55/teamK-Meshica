# Backend OTel API Instrumentation Exec Plan

- Status: Active
- Design doc: `../../../backend/docs/design-doc/backend-otel-api-instrumentation.md`
- Target area: `backend`
- Related issue: none
- Created: 2026-05-06

## 目的

Go API の主要 RPC を OpenTelemetry で観測できる状態にし、MVP 導線の遅延箇所、失敗箇所、DB / cache / 外部サービス依存の状態を X-Ray / CloudWatch で追えるようにする。

## 対象範囲

- `backend/src/cmd/api/main.go`
- `backend/src/infrastructure/otel/`
- `backend/src/infrastructure/database/postgres.go`
- `backend/src/route/route.go`
- P0 / P1 RPC の `handler`
- P0 / P1 RPC の `usecase`
- 主要 infrastructure adapter
  - PostgreSQL
  - Redis/Valkey cache
  - ML gRPC client
  - S3 avatar storage
  - Cognito auth adapter

## スコープ外

- mobile / ML Python service の計装
- 本番 sampling policy の最終決定
- dashboard / alarm の完全整備
- P2 API の全層計装
- ログ相関 ID の全体導入

## 前提

- OTel SDK 初期化は `backend/src/infrastructure/otel/otel.go` に存在する。
- `cmd/api/main.go` は `InitOTel` を呼び、shutdown hook を持つ。
- 2026-04-26 の初期導入では `GetUserProfile` 周辺だけを手動計装した。
- `backend/AGENTS.md` は監視方式を ADOT としている。
- 参照指定されている `.opencode/memories/code_review_rule.md` は現時点で存在しない。

## issue 対応範囲

親 issue は未指定。

今回の docs 作成では、既存計装 / 未計装の棚卸しと主要 API の計装完了に向けた実装順を定義する。後続で子 issue を切る場合は、入口自動計装、DB 自動計装、P0 RPC 計装、外部依存計装に分ける。

## 実施ステップ

1. 入口自動計装の方式を決める。
   - Connect interceptor を優先候補にする。
   - Echo middleware だけで RPC 名が安定して取れるか確認する。
   - root span の重複が起きない構成にする。

2. DB 自動計装を入れる。
   - `backend/src/infrastructure/database/postgres.go` を対象にする。
   - `sqlx.Open("postgres", ...)` の置き換え方法を確認する。
   - DB stats metric を登録する。

3. P0 RPC の handler / usecase span を追加する。
   - `IdentityService.StartLogin`
   - `IdentityService.SyncIdentity`
   - `MatchmakingService.StartMatchmakingV2`
   - `MatchmakingService.CancelMatchmaking`
   - `MatchmakingService.SubscribeMyMatchmakingStatus`
   - `InteractionService.ListParties`
   - `InteractionService.ListPartyMessages`
   - `InteractionService.SendPartyMessage`

4. P1 RPC の handler / usecase span を追加する。
   - avatar upload
   - buddy invite / buddy relation
   - party participants / message event stream
   - destination / topic recommendation

5. infrastructure adapter を計装する。
   - matchmaking repository transaction
   - matchmaking cache hit / miss / fallback
   - ML gRPC client
   - S3 avatar storage
   - Cognito verifier / sync identity

6. stream RPC の扱いを検証する。
   - request lifetime span が長時間になっても問題ないか確認する。
   - poll loop / send loop に子 span または event を置く必要を判断する。

7. 機微情報の混入を確認する。
   - token
   - email
   - authorization URL
   - PKCE challenge
   - presigned POST fields
   - message body
   - latitude / longitude

8. local / dev で疎通確認する。
   - local collector 未起動時の API 挙動
   - local collector 起動時の trace export
   - dev ECS + ADOT sidecar で X-Ray / CloudWatch に出ること

## 検証観点

- `go test ./...` が通る。
- `python3 scripts/lint_repo_rules.py` が通る。
- P0 RPC の trace に request 入口、handler、usecase、DB / cache / external adapter が含まれる。
- DB query span または DB stats metric が出る。
- cache fallback / update failure が trace または metric で判別できる。
- Connect error code が span attribute に残る。
- stream RPC の span が意図せず漏れ続けない。
- 機微情報が trace attribute に出ない。

## 未確定事項

- Connect interceptor と Echo middleware の採用判断。
- `otelsql` 導入時の driver 名と `lib/pq` 継続可否。
- stream RPC の子 span 粒度。
- production sampling rate。
- 最小 dashboard / alarm セット。

## 進捗メモ

- 2026-05-06: 現状の OTel 計装範囲を棚卸しし、design doc と exec plan を作成。
- 2026-05-06: `MatchmakingService.StartMatchmakingV2` / `CancelMatchmaking` / `SubscribeMyMatchmakingStatus` の handler / usecase span を追加。位置情報の生値は attribute に入れず、user id、party id、status、stream outcome を記録する方針にした。
- 2026-05-06: `IdentityService.StartLogin` / `SyncIdentity` の handler / usecase / Cognito verifier / user sync repository span を追加。token、email 全体、authorization URL は attribute に入れず、email domain、user id、organization id を記録する方針にした。Cognito 内部の OIDC discovery / JWKS / token verification / userinfo は個別 span ではなく `VerifyAndFetchProfile` span 内の event に畳んだ。
- 2026-05-06: `InteractionService.ListParties` / `ListPartyMessages` / `SendPartyMessage` の handler / usecase / 主要 repository span を追加。message body は attribute に入れず、user id、party id、message id、件数、limit を記録する方針にした。
- 2026-05-06: `MatchmakingService.CreateMyInviteCode` / `CreateBuddyByInviteCode` / `DeleteMyBuddy` の handler / usecase span を追加。invite code と位置情報の生値は attribute に入れず、has flags、user id、buddy id、status、距離判定結果のみ記録する方針にした。
- 2026-05-06: `InteractionService.ListPartyParticipants` / `SubscribeMyMessageEvents`、`DestinationRecommendationService.RequestDestinationRecommendation`、`TopicRecommendationService.RequestTopicRecommendation` の handler / usecase span を追加。stream 系はイベントごとに子 span を増やさず、status / message event を親 span の event と count attribute に畳む方針にした。
