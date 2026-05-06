# Backend OTel API Instrumentation Design Doc

- Status: Draft
- Related issue: none
- Target area: `backend`
- Exec plan: `../../../docs/exec-plans/active/2026-05-06-backend-otel-api-instrumentation.md`
- Related docs:
  - `../../../docs/exec-plans/completed/2026-04-26-backend-local-otel-xray.md`
  - `../otel/otel-implementation.md`
  - `../otel/otel-local-to-aws.md`
- Related code:
  - `backend/src/cmd/api/main.go`
  - `backend/src/infrastructure/otel/otel.go`
  - `backend/src/infrastructure/database/postgres.go`
  - `backend/src/route/route.go`
  - `backend/src/handler/`
  - `backend/src/usecase/`
  - `backend/src/infrastructure/`

## 1. 目的

Go API の主要 RPC について、OpenTelemetry の trace / metric で request の入口、業務 usecase、DB / cache / 外部サービス呼び出し、主要な失敗理由を追える状態にする。

初期導入では `GetUserProfile` 周辺だけを手動計装していた。次段階では mobile の主要導線で使う API を優先し、X-Ray / CloudWatch で遅延箇所と失敗箇所を短時間で特定できることを完了条件にする。

## 2. 現状サマリ

OTel SDK の初期化と一部 RPC の手動 span は実装済みだが、HTTP / Connect の入口自動計装、DB driver 自動計装、matchmaking / interaction / auth / recommendation の大半は未計装である。

完了済み:

- `backend/src/infrastructure/otel/otel.go`
  - OTLP trace exporter
  - OTLP metric exporter
  - `service.name = meshica-backend`
  - `service.namespace = meshica`
  - TraceContext / Baggage propagator
  - `AlwaysSample`
- `backend/src/cmd/api/main.go`
  - `otelinfra.InitOTel`
  - shutdown hook
- `backend/src/handler/user.go`
  - `GetUserProfile`
  - `CreateMyAvatarUpload`
  - `FinalizeMyAvatarUpload`
  - `UpdateMyProfile`
- `backend/src/handler/admin.go`
  - `ListUsers`
  - `SearchUsers`
  - `UpdateUserActivation`
- `backend/src/usecase/get_user_profile.go`
- `backend/src/usecase/update_my_profile.go`
- `backend/src/handler/matchmaking.go`
  - `StartMatchmakingV2`
  - `CancelMatchmaking`
  - `SubscribeMyMatchmakingStatus`
  - `sendMyMatchmakingStatus`
  - `CreateMyInviteCode`
  - `CreateBuddyByInviteCode`
  - `DeleteMyBuddy`
- `backend/src/usecase/start_matchmaking_v2.go`
  - `Execute`
  - `Watch`
  - `updateLocationIfNeeded`
- `backend/src/usecase/cancel_matchmaking.go`
- `backend/src/usecase/get_my_matchmaking_status_snapshot.go`
- `backend/src/usecase/buddy_invite.go`
- `backend/src/usecase/create_buddy.go`
- `backend/src/usecase/delete_my_buddy.go`
- `backend/src/handler/identity.go`
  - `StartLogin`
  - `SyncIdentity`
- `backend/src/usecase/start_login.go`
- `backend/src/usecase/sync_identity.go`
- `backend/src/infrastructure/auth/cognito_sync_identity.go`
  - `VerifyAndFetchProfile`
  - OIDC discovery / JWKS fetch / access token verification / userinfo fetch は親 span 内の event として記録
- `backend/src/infrastructure/community/sync_identity_repository.go`
  - `FindByAuthID`
  - `Create`
  - `ResolveByEmailDomain`
- `backend/src/infrastructure/community/`
  - `PostgresUserProfileQueryRepository.FindByUserID`
  - `PostgresUserRepository.FindByID`
  - `PostgresUserRepository.Save`
  - `PostgresUserIDLookupRepository.FindByExternalID`
  - `PostgresOrganizationRepository.FindByID`
- `backend/src/handler/interaction.go`
  - `ListParties`
  - `ListPartyMessages`
  - `ListPartyParticipants`
  - `SendPartyMessage`
  - `SubscribeMyMessageEvents`
- `backend/src/usecase/list_parties.go`
- `backend/src/usecase/list_party_messages.go`
- `backend/src/usecase/list_party_participants.go`
- `backend/src/usecase/send_party_message.go`
- `backend/src/usecase/subscribe_my_message_events.go`
- `backend/src/infrastructure/interaction/`
  - `PostgresListPartiesQueryRepository.ListPartiesByUserID`
  - `PostgresListPartyMessagesQueryRepository.ListLatestPartyMessages`
  - `PostgresListPartyMessagesQueryRepository.ListPartyMessagesBefore`
  - `PostgresPartyRepository.FindByID`
  - `PostgresMessageRepository.Create`
- `backend/src/handler/destination_recommendation.go`
  - `RequestDestinationRecommendation`
- `backend/src/usecase/request_destination_recommendation.go`
- `backend/src/handler/topic_recommendation.go`
  - `RequestTopicRecommendation`
- `backend/src/usecase/request_topic_recommendation.go`

未完了:

- Echo / Connect の全 request 入口の自動 span
- PostgreSQL driver / sqlx の自動 span と DB stats metric
- `MatchmakingService` のうち `StartMatchmaking` / `GetMyMatchmakingStatus` / waiting count 系 RPC
- buddy invite / buddy relation repository
- matchmaking worker
- ML gRPC client
- S3 avatar storage
- Redis/Valkey cache access

## 3. 主要 API 優先順位

MVP の主要導線を優先する。

P0:

- `IdentityService.StartLogin`
- `IdentityService.SyncIdentity`
- `UserService.GetUserProfile`
- `UserService.UpdateMyProfile`
- `MatchmakingService.StartMatchmakingV2`
- `MatchmakingService.CancelMatchmaking`
- `MatchmakingService.SubscribeMyMatchmakingStatus`
- `InteractionService.ListParties`
- `InteractionService.ListPartyMessages`
- `InteractionService.SendPartyMessage`

P1:

- `UserService.CreateMyAvatarUpload`
- `UserService.FinalizeMyAvatarUpload`
- `MatchmakingService.CreateMyInviteCode`
- `MatchmakingService.CreateBuddyByInviteCode`
- `MatchmakingService.DeleteMyBuddy`
- `InteractionService.ListPartyParticipants`
- `InteractionService.SubscribeMyMessageEvents`
- `DestinationRecommendationService.RequestDestinationRecommendation`
- `TopicRecommendationService.RequestTopicRecommendation`

P2:

- `AdminService.*`
- `HelloService.SayHello`
- load test runner / debug client
- one-off operational commands

`AdminService` は現時点で handler 計装済みだが、MVP user-facing 導線ではないため、残りの repository / usecase 計装は P2 とする。

## 4. 採用する計装方針

### 4.1 request 入口

Echo / Connect の route 境界で全 RPC に root span を作る。

候補:

- Echo middleware: `go.opentelemetry.io/contrib/instrumentation/github.com/labstack/echo/otelecho`
- Connect interceptor: `connectrpc.com/otelconnect`
- net/http wrapper: `go.opentelemetry.io/contrib/instrumentation/net/http/otelhttp`

Connect RPC 名、protocol、status code を安定して取れるなら Connect interceptor を優先する。Echo 側のみで十分な route 名が取れない場合、Connect handler を wrap する。

### 4.2 handler / usecase

handler と usecase は主要 RPC だけ手動 span を置く。

原則:

- handler span は request decode、認証 user 解決、connect error mapping を観測する。
- usecase span は業務判断、分岐、外部依存の調停を観測する。
- 単純 pass-through の薄い層には無理に span を増やさない。

### 4.3 repository / infrastructure

DB query 自体は `otelsql` などの driver 自動計装へ寄せる。repository span は、DB query だけでは業務的に読めないまとまりがある場合に限定する。

例:

- `StartMatchmakingV2` の waiting 更新 transaction
- worker の party 作成 transaction
- cache fallback を含む read path
- external service call を含む adapter

### 4.4 DB / cache

PostgreSQL:

- `backend/src/infrastructure/database/postgres.go` で driver を自動計装する。
- DB stats metric を登録する。
- SQL text の扱いは機微情報と cardinality を確認してから決める。

Redis/Valkey:

- cache hit / miss / fallback / update failure を trace attribute または metric で取る。
- cache 更新失敗は user-facing API 失敗にしないが、span event / metric で検知可能にする。

### 4.5 外部サービス

ML gRPC:

- `destination-recommender`
- `topic-generator`
- internal matchmaking service client

gRPC client interceptor で trace context を伝搬し、手動 span では request count、timeout、fallback provider を属性に残す。

Cognito / S3:

- token、authorization URL、presigned POST fields は attribute に入れない。
- provider name、operation、result、error code 程度に留める。

## 5. span 命名と属性方針

span name は、既存の `UserHandler.GetUserProfile` 形式を維持する。

命名:

- `IdentityHandler.StartLogin`
- `SyncIdentityUseCase.Execute`
- `MatchmakingHandler.StartMatchmakingV2`
- `StartMatchmakingV2UseCase.Execute`
- `StartMatchmakingV2UseCase.Watch`
- `InteractionHandler.SendPartyMessage`
- `SendPartyMessageUseCase.Execute`
- `PostgresMatchmakingRepository.StartWaitingWithBuddyByUserID`

共通属性:

- `meshica.rpc_service`
- `meshica.rpc_method`
- `meshica.login_user_id`
- `meshica.target_user_id`
- `meshica.party_id`
- `meshica.matchmaking_status`
- `meshica.buddy_status`
- `meshica.organization_id`
- `meshica.cache.hit`
- `meshica.cache.fallback`
- `meshica.provider`

高 cardinality になりやすい値や機微情報は入れない。

入れない値:

- bearer token
- access token
- authorization URL 全体
- PKCE challenge
- presigned POST fields
- message body
- user bio
- email address
- latitude / longitude の生値

## 6. error 記録方針

handler:

- Connect error に写像した後の code を attribute に残す。
- `span.RecordError` は user-facing error として意味があるものに限定する。
- validation error は `InvalidArgument` として記録するが、入力値は残さない。

usecase:

- domain error は `codes.Error` と `meshica.error_kind` を付与する。
- not found / already waiting など期待される分岐は、必要に応じて `span.SetStatus(codes.Ok, ...)` のまま attribute に残す。

infrastructure:

- DB / Redis / S3 / Cognito / ML gRPC の技術的失敗は `RecordError` する。
- fallback 成功時も fallback 発生を attribute または event で残す。

## 7. metrics 方針

初期は trace を正として、metrics は次に絞る。

- DB connection pool stats
- RPC request count / latency
- RPC error count by service / method / code
- cache hit / miss / fallback count
- cache update failure count
- ML gRPC call latency / error count
- matchmaking worker run count / duration / failed organization count

独自 metric を追加する場合は、CloudWatch で維持費が増えすぎないよう label cardinality を抑える。

## 8. 実装配置方針

- `backend/src/infrastructure/otel/`
  - OTel SDK 初期化
  - middleware / interceptor factory
  - 共通 attribute helper
- `backend/src/infrastructure/database/postgres.go`
  - DB driver 自動計装
  - DB stats metric registration
- `backend/src/route/route.go`
  - Connect handler の interceptor / wrapper 適用
- `backend/src/handler/`
  - P0 / P1 RPC の handler span
- `backend/src/usecase/`
  - P0 / P1 usecase span
- `backend/src/infrastructure/*`
  - DB transaction、cache、ML gRPC、S3、Cognito adapter の span / metric

OTel の vendor package は、原則 `infrastructure/otel` と infrastructure adapter に閉じ込める。ただし handler / usecase の手動 span は既存実装と同じく各ファイルで `go.opentelemetry.io/otel` を直接使うことを許容する。

## 9. スコープ外

- mobile の client-side tracing
- ML Python service の tracing
- production sampling policy の最終設計
- alert / dashboard の完全整備
- log と trace の相関 ID 埋め込み
- P2 API の全層完全計装

## 10. テスト・検証観点

- API 起動時に OTel 初期化失敗時の挙動が明確である。
- `OTEL_EXPORTER_OTLP_ENDPOINT` 未指定時に `localhost:4317` へ送る。
- P0 RPC の trace が request 入口から handler / usecase / infrastructure までつながる。
- DB query span または DB stats metric が出る。
- stream RPC で span が長時間閉じないまま残る場合の扱いが意図通りである。
- token / email / message body / location 生値が attribute に入らない。
- cache fallback と外部サービス失敗が trace で判別できる。
- OTel collector 未起動の local 環境で API が過度に不安定にならない。

## 11. 未確定事項

- Connect interceptor と Echo middleware のどちらを root span の正とするか。
- `otelsql` で `lib/pq` を継続するか、driver 変更を伴うか。
- stream RPC の span lifetime を request lifetime に合わせるか、poll / send loop 内に子 span を切るか。
- production sampling rate。
- X-Ray / CloudWatch 上の dashboard / alarm の最小セット。
