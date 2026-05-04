# Load Testing Auth Bypass Design Doc

- Status: Draft
- 関連 issue: none
- 対応する負荷試験 design doc: [docs/design-docs/load-testing.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/design-docs/load-testing.md)
- 対応する runbook: [docs/load-testing-runbook.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/load-testing-runbook.md)
- 対象領域: `backend`, `infra`
- 関連コード:
  - [backend/src/route/route.go](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/backend/src/route/route.go)
  - [backend/src/infrastructure/auth/stub_authenticated_user_resolver.go](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/auth/stub_authenticated_user_resolver.go)
  - [backend/src/handler/matchmaking.go](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/matchmaking.go)
  - [backend/src/handler/interaction.go](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/interaction.go)
  - [backend/src/cmd/match-worker/main.go](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/backend/src/cmd/match-worker/main.go)

## 1. 目的

PERMAN 認証では、実在する社内メールアドレスがないと user を作れない。そのため、500 人 / 3000 人規模の負荷試験で PERMAN を通して test user を用意することは現実的ではない。

この design doc は、PERMAN を使わずに、負荷試験専用 test user で既存の matchmaking / chat RPC を叩くための実装方針を定義する。

## 2. 結論

推奨案は、既存 Go API と同じ image を使い、負荷試験専用の ECS service を別建てし、その service だけ `AUTH_API_AUTH_PROVIDER=stub` にすることである。

```text
load generator EC2
  -> load-test Go API service (AUTH_API_AUTH_PROVIDER=stub)
  -> Aurora

match-worker
  -> Aurora
  -> python ML service
```

重要な点:

- load-test Go API は既存 handler / usecase / repository をそのまま使う。
- 認証だけを `stub` に切り替える。
- `Authorization: Bearer <user_id>` の `<user_id>` をそのまま login user として扱う。
- match worker は従来通り Aurora の waiting users を拾い、Python ML service を叩く。
- `load generator EC2 -> proxy -> go server -> python server` のような中間 proxy は原則不要。

## 3. 現行 backend の認証構造

[backend/src/route/route.go](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/backend/src/route/route.go) では `AUTH_API_AUTH_PROVIDER` により認証方式を切り替えている。

```go
switch strings.TrimSpace(strings.ToLower(os.Getenv(authProviderEnvKey))) {
case authProviderStub:
    authenticatedUserResolver = authinfra.NewStubAuthenticatedUserResolver()
case authProviderCognito:
    ...
default:
    panic("AUTH_API_AUTH_PROVIDER must be one of: cognito, stub")
}
```

`stub` の実装は [backend/src/infrastructure/auth/stub_authenticated_user_resolver.go](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/auth/stub_authenticated_user_resolver.go) にある。

```text
Authorization: Bearer <token>
```

この `<token>` を内部 user id として扱う。つまり、負荷試験では次のように呼べばよい。

```text
Authorization: Bearer 00000000-0000-0000-0000-000000000001
```

handler は `AuthenticatedUserResolver` から返った user id を usecase に渡すだけなので、PERMAN / Cognito を通さずに matchmaking / interaction の本体処理へ進める。

## 4. なぜ proxy ではなく別 Go API service か

### 4.1 proxy だけでは既存 Go API の認証を突破できない

既存の Go API service が `AUTH_API_AUTH_PROVIDER=cognito` のままなら、proxy が fake token を付けても Go API 側で Cognito 検証に失敗する。

```text
load generator -> proxy -> existing Go API (cognito)
```

この構成は、proxy が署名済み Cognito token を作れない限り成立しない。

### 4.2 proxy が直接 usecase を呼ぶなら、それは実質 second Go API

proxy が DB に接続し、handler / usecase 相当の処理を持ち始めると、既存 Go API と別実装になり、負荷試験の意味が薄くなる。測りたいのは既存 Go API の handler / usecase / repository / DB の負荷である。

したがって、既存 Go API image をそのまま使い、認証 resolver だけ stub にするのが最小である。

## 5. 推奨アーキテクチャ

### 5.1 dev / staging

```text
public subnet
  load generator EC2

private subnet
  load-test Go API ECS service
    AUTH_API_AUTH_PROVIDER=stub
    same Go image
    same DB secret
    same route.RegisterRoutes

  normal Go API ECS service
    AUTH_API_AUTH_PROVIDER=cognito

  match-worker ECS service
    same worker as current
    ML_ENDPOINT=python:50051

  python ML ECS service
    Service Connect: python:50051

  Aurora
```

load-test Go API は本番 user traffic から切り離す。外部公開しない。load generator EC2 からだけ到達できるようにする。

### 5.2 request flow

`StartMatchmakingV2`:

```text
load generator EC2
  -> load-test Go API
     -> StubAuthenticatedUserResolver
     -> StartMatchmakingV2 handler
     -> StartMatchmakingV2UseCase
     -> Aurora users.match_making_status = waiting

match-worker
  -> Aurora waiting users を取得
  -> python ML service CreateMatches
  -> Aurora parties / party_memberships を作成

load-test Go API stream
  -> active party を polling
  -> load generator に party_id を返す
```

`SubscribeMyMatchmakingStatus`:

```text
load generator EC2
  -> load-test Go API
     -> StubAuthenticatedUserResolver
     -> GetMyMatchmakingStatusUseCase
     -> Aurora
     -> stream response
```

`SendPartyMessage`:

```text
load generator EC2
  -> load-test Go API
     -> StubAuthenticatedUserResolver
     -> SendPartyMessageUseCase
     -> party membership check
     -> Aurora messages insert
```

## 6. Test user 作成方針

PERMAN / Cognito は通さず、DB に負荷試験用 user を直接 seed する。

### 6.1 専用 organization

load test 専用 organization を 1 つ作る。

例:

```text
organization_id = 00000000-0000-0000-0000-00000000f001
domain = loadtest.local
name = Load Test Organization
```

実 organization と混ぜない。

### 6.2 users

`users` table は `auth_id`, `email` が `NOT NULL UNIQUE` なので、test user でも一意な値を入れる。

例:

```text
id      = deterministic UUID
auth_id = deterministic UUID
email   = loadtest+000001@loadtest.local
name    = Load Test User 000001
match_making_status = none
is_active = true
```

stub 認証では `auth_id` は使わない。ただし schema 制約上必要なので入れる。

### 6.3 token file

load generator は `users.id` を token として使う。

```json
[
  {
    "user_id": "00000000-0000-0000-0000-000000000001",
    "authorization": "Bearer 00000000-0000-0000-0000-000000000001"
  }
]
```

## 7. 実装タスク

### 7.1 backend

新しい business logic は不要である。既に `AUTH_API_AUTH_PROVIDER=stub` があるため、Go API code は原則そのまま使う。

必要なら追加するもの:

- load test 用 seed / cleanup command
- load test user token file generator
- run id を request metadata から log / trace に載せる middleware

Go image も原則は既存 image と同じでよい。stub 認証は runtime env の `AUTH_API_AUTH_PROVIDER=stub` で切り替えるため、stub のためだけに別 image を build しない。

### 7.2 infra

dev / staging に load-test Go API ECS service を追加する。

要件:

- same Go image を使う。
- `AUTH_API_AUTH_PROVIDER=stub` を設定する。
- DB secret / env は normal Go API と同じものを使う。
- internal ALB で到達可能にする。
- public internet へ直接公開しない。
- security group inbound は load generator EC2 security group からだけ許可する。
- desired count は既定 `0`。試験時だけ `1` 以上にする。
- service name は例として `meshica-go-loadtest-dev-service`。
- log group は normal Go API と分ける。

実装では安全のため、Terraform の `loadtest_go_desired_count` 既定値は `0` とする。試験時だけ `1` 以上に上げる。

既存 normal Go API service はそのまま残す。

```text
normal Go API service
  AUTH_API_AUTH_PROVIDER=cognito
  user traffic 用

load-test Go API service
  AUTH_API_AUTH_PROVIDER=stub
  load generator EC2 専用
```

### 7.3 実施手順

#### Step 1: infra に load-test Go API service を追加する

Terraform または ECS 定義に、既存 Go API service とほぼ同じ service を 1 つ追加する。

作るもの:

- ECS task definition: 既存 Go API と同じ image / command を使う
- ECS service: `meshica-go-loadtest-<env>-service`
- CloudWatch log group: `/ecs/meshica-<env>/go-loadtest`
- security group: load generator EC2 からだけ inbound 許可
- 到達経路: internal ALB

変える env:

```text
AUTH_API_AUTH_PROVIDER=stub
OTEL_SERVICE_NAME=meshica-go-loadtest-<env>
```

同じにする env:

```text
DB_* / DB secrets
DESTINATION_RECOMMENDER_*
TOPIC_GENERATOR_*
AVATAR_*
```

#### Step 2: Go image を用意する

既に dev / staging に deploy 済みの Go image が使えるなら、新規 push は不要である。

| 状況 | やること |
| --- | --- |
| 既存 image に `AUTH_API_AUTH_PROVIDER=stub` 実装が入っている | その image tag を load-test service に指定する |
| seed / cleanup command や log middleware を追加した | GitHub Actions で Go image を push し、その tag を load-test service に指定する |

今回の本質は image push ではなく、新しい ECS service の env を `stub` にすることである。

#### Step 3: load-test service へ反映する

Actions で image を push した場合も、反映先は通常 Go API service だけではなく load-test Go API service にも task definition を登録 / update する必要がある。

理想:

- 通常 deploy: `meshica-go-<env>-service` を更新
- 負荷試験 deploy: `meshica-go-loadtest-<env>-service` を更新

GitHub Actions には `deploy_go_loadtest` と `loadtest_desired_count` を追加する。負荷試験時は `deploy_go_loadtest=true`、起動したい場合は `loadtest_desired_count=1` を指定する。

#### Step 4: test users を DB に seed する

PERMAN / Cognito は使わない。DB に直接 test organization と test users を作る。

作るもの:

- load test 専用 organization
- 500 / 1000 / 3000 test users
- token file

token file は `users.id` を bearer token として使う。

```text
Authorization: Bearer <users.id>
```

#### Step 5: load generator EC2 から疎通する

load generator EC2 から load-test Go API service にだけアクセスする。

```text
load generator EC2
  -> load-test Go API endpoint
```

Terraform output:

```text
loadtest_api_internal_url
loadtest_generator_security_group_id
```

負荷試験用 EC2 には `loadtest_generator_security_group_id` を付け、`loadtest_api_internal_url` を target endpoint として使う。

通常 Go API endpoint には負荷試験 traffic を流さない。

smoke で確認すること:

- `Authorization: Bearer <test-user-id>` で `GetMyMatchmakingStatus` が通る
- `StartMatchmakingV2` が unauthenticated にならない
- test user の `users.match_making_status` が `waiting` になる
- match-worker が waiting user を拾う
- Python ML service が呼ばれる
- party が作られる

#### Step 6: 負荷試験を実行する

runbook の順に進める。

1. 10 users smoke
2. 50 users baseline
3. 500 users realistic peak
4. 500 users high peak
5. 3000 spike

#### Step 7: 後片付けする

- load-test ECS service desired count を `0` にする、または service を削除する
- load generator EC2 を terminate する
- test organization の parties / messages / memberships を cleanup する
- test users の status を `none` に戻す、または test users を削除する

### 7.4 何が新しく誕生するか

新しく誕生するもの:

- load-test 専用 Go ECS service
- load-test 専用 CloudWatch log group
- load-test 専用 security group または ingress rule
- load-test 専用 test organization / test users
- load-test 用 token file

新しく作らないもの:

- 負荷試験専用 Python ML service
- 認証 bypass proxy service
- PERMAN test accounts
- 通常 Go API の stub 化

既存のまま使うもの:

- Go API image
- backend handler / usecase / repository
- Aurora
- match-worker
- Python ML service

### 7.5 load generator

load generator は次を行う。

- token file から user ごとの `Authorization` header を読む。
- user ごとに `SubscribeMyMatchmakingStatus` stream を開く。
- scenario に応じて `StartMatchmakingV2` を 1 user 1 回呼ぶ。
- match 成立後に `ListParties` / `ListPartyParticipants` / `SendPartyMessage` を呼ぶ。
- request metadata に run id / scenario / virtual user id を付ける。

### 7.6 cleanup

run 後に次を test organization に限定して戻す。

- users.match_making_status を `none` に戻す。
- test organization の parties / party_memberships / messages を削除または inactive 化する。
- buddy 関連 test data を削除する。
- load generator EC2 を terminate する。

## 8. セキュリティ制約

load-test Go API は危険な service として扱う。`Authorization: Bearer <任意 user_id>` で user impersonation できるためである。

必須制約:

- production には原則 deploy しない。
- deploy する場合も明示承認を必須にする。
- public internet に公開しない。
- WAF / CloudFront の通常公開経路に載せない。
- security group で load generator EC2 からだけ許可する。
- `AUTH_API_AUTH_PROVIDER=stub` の service 名、log group、tag に `loadtest` を入れる。
- 試験後に ECS service desired count を 0 または service 自体を削除する。
- real organization の user id を token file に入れない。

## 9. 実装依頼の骨子

Codex に実装させる場合は、次の方針で依頼する。

```text
backend / infra タスクです。

目的:
PERMAN 認証を通さず、負荷試験用 test users で matchmaking / interaction RPC を叩けるようにしたい。

方針:
- 既存 Go API image を再利用した load-test 専用 ECS service を追加する
- その service だけ AUTH_API_AUTH_PROVIDER=stub にする
- 既存 normal Go API service は cognito のまま触らない
- load-test service は public internet に公開せず、load generator EC2 からだけ到達できるようにする
- match-worker / python ML service は既存のものを使う

実装範囲:
- infra/env/dev に load-test Go API ECS service / security group / log group / task definition 差分を追加
- 必要なら .github/task-definitions に load-test task definition を追加
- backend 側に load test user seed / cleanup command を追加する
- docs/load-testing-runbook.md に実行手順を追記する

禁止:
- production の通常 Go API を stub 認証にしない
- 既存 PERMAN / Cognito 認証を弱めない
- real user organization に test users を混ぜない
```

## 10. 未確定事項

- load-test Go API の internal ALB を Route53 private hosted zone に登録するか、ALB DNS 名をそのまま使うか。
- load generator EC2 を private subnet + SSM にするか public subnet にするか。
- test user seed / cleanup を Go command にするか SQL migration 風 script にするか。
- existing dev DB を使うか、負荷試験用 staging DB を分けるか。
- 3000 user spike 時に normal dev user への影響を完全に避けるため、別 staging 環境を作るか。
