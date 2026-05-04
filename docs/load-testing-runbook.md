# Load Testing Runbook

- Status: Draft
- 対応する design doc: [docs/design-docs/load-testing.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/design-docs/load-testing.md)
- 認証 bypass 設計: [docs/design-docs/load-testing-auth-bypass.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/design-docs/load-testing-auth-bypass.md)
- 対応する exec plan: [docs/exec-plans/active/2026-05-04-load-testing.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/exec-plans/active/2026-05-04-load-testing.md)
- 対象読者: 初めて Meshica の負荷試験を実施する人

## 1. この doc の目的

この doc は、負荷試験の実施方法を具体化する runbook である。

特に次の疑問に答える。

- 負荷試験用 EC2 はどれくらいの性能が必要か。
- 500 人利用を再現するとき、500 user account が必要か。
- 1 user が 500 request すれば 500 人相当とみなせるか。
- 初回はどの順番で、何を準備し、何を見ればよいか。

設計上の測定指標や合格基準は design doc を正とする。この runbook は、実際に手を動かすための手順に寄せる。

## 2. 結論

### 2.1 EC2 は最初から巨大でなくてよい

初回は `c7i.large` または同等の 2 vCPU / 4 GiB 程度から始めてよい。

ただし、負荷生成 EC2 が先に詰まると backend の限界ではなく「負荷ツールの限界」を測ってしまう。そのため、負荷試験中は target 側だけでなく load generator 側の CPU、memory、network、open files、connection error も見る。

目安:

| 試験 | load generator |
| --- | --- |
| smoke / baseline | `c7i.large` 1 台で十分 |
| 500 concurrent streams | `c7i.large` 1 台から開始し、CPU 60% 超または client error が出たら増強 |
| 3000 spike | `c7i.xlarge` 以上、または複数 EC2 に分散 |

重要なのは instance type の名前ではなく、負荷生成側が bottleneck になっていないことを確認することである。

### 2.2 500 人シナリオは原則 500 user account を使う

マッチング負荷試験では、原則として 500 個の test user account を用意する。

理由:

- `StartMatchmakingV2` は user の matchmaking status を更新するため、同じ user で 500 回叩いても 500 人が waiting になるわけではない。
- `SubscribeMyMatchmakingStatus` は user ごとの状態 stream なので、同じ user 500 stream では fan-out や state 分散が現実とずれる。
- worker は waiting user 数、party 作成数、DB 更新数に依存するため、distinct user 数が重要。
- chat / party API も party membership に依存するため、1 user 連打では実際の party 分散を再現できない。

1 user が 500 request する方法は、認証や stateless な read API の単純な限界測定には使える。ただし、matching / status / stream / party / message の end-to-end 負荷試験では使わない。

### 2.3 PERMAN 認証は負荷試験では通さない

PERMAN 認証では実在する社内メールアドレスが必要なため、500 / 3000 test users を PERMAN 経由で作ることはしない。

負荷試験では、別途 load-test Go API ECS service を立て、その service だけ `AUTH_API_AUTH_PROVIDER=stub` にする。load generator は `Authorization: Bearer <test-user-id>` を付けて RPC を叩く。

```text
load generator EC2
  -> load-test Go API service
     AUTH_API_AUTH_PROVIDER=stub
  -> Aurora

match-worker
  -> Aurora
  -> python ML service
```

通常 Go API service は `cognito` のまま触らない。

## 2.4 あなたがやる手順

初回の作業順はこれでよい。

1. infra に load-test Go API ECS service を追加する。
   - 既存 Go API と同じ image を使う。
   - env は `AUTH_API_AUTH_PROVIDER=stub` にする。
   - normal Go API service は変更しない。
   - Terraform の既定 desired count は `0`。試験時だけ `1` に上げる。
2. load-test service の到達経路を作る。
   - internal ALB を使い、public internet に出さない。
   - load generator EC2 からだけ叩けるようにする。
3. 必要なら GitHub Actions を更新する。
   - 既存 image を使うだけなら image push は不要。
   - code 変更がある場合だけ Go image を push する。
   - `deploy_go_loadtest=true` で load-test Go API service に反映する。
   - 起動する場合は `loadtest_desired_count=1` にする。
4. DB に load test 専用 organization / users を seed する。
   - 500 / 1000 / 3000 users。
   - `users.id` を bearer token として使う。
5. load generator EC2 を作る。
   - Terraform で `enable_loadtest_generator_ec2=true` を指定して作る。
   - EC2 は private subnet に配置し、Terraform output の `loadtest_generator_security_group_id` が付く。
   - SSM Session Manager で接続する。SSH / public IP は使わない。
   - Terraform output の `loadtest_api_internal_url` を endpoint にする。
6. smoke する。
   - `Authorization: Bearer <test-user-id>` で `GetMyMatchmakingStatus` が通ること。
   - `StartMatchmakingV2` が unauthenticated にならないこと。
   - worker が waiting users を拾い、Python ML service まで流れること。
7. 10 / 50 / 500 / 3000 の順に負荷を上げる。
8. 試験後に load-test service を止め、test data と EC2 を cleanup する。

## 3. user 数と request 数の考え方

負荷試験では、次を分けて考える。

| 概念 | 意味 | Meshica での例 |
| --- | --- | --- |
| users | distinct な test user account 数 | 500 人分の user id |
| virtual users | 負荷ツール上の並列実行単位 | 500 goroutines / VUs |
| requests | API 呼び出し回数 | `StartMatchmakingV2` 500 回 |
| streams | 開きっぱなしの server streaming connection | `SubscribeMyMatchmakingStatus` 500 本 |

「500 人が home を開いている」は、500 test users が 500 本の status stream を維持している状態に近い。

「500 人が match button を押す」は、500 distinct users がそれぞれ 1 回 `StartMatchmakingV2` を呼ぶ状態に近い。

「1 人が 500 回 match button を押す」は、repeat / idempotency / rate limit の試験であり、500 人利用の再現ではない。

## 4. 初回に用意するもの

### 4.1 Test data

最低限、次を用意する。

- load test 専用 organization
- 500 test users
- 1000 test users
- 3000 test users
- 各 test user の認証 token または session
- run 後に matchmaking status / party / message を cleanup する手段

最初から 3000 users を使わず、500 users で end-to-end が通ることを確認してから増やす。

### 4.2 Token file

負荷ツールは user ごとの token を読む。

例:

```json
[
  {
    "user_id": "load-user-0001",
    "authorization": "Bearer ..."
  },
  {
    "user_id": "load-user-0002",
    "authorization": "Bearer ..."
  }
]
```

この file は commit しない。EC2 上の一時 file、SSM Parameter Store、Secrets Manager のいずれかで扱う。

### 4.3 Run id

試験ごとに run id を決める。

例:

```text
loadtest-20260504-1200-baseline
```

request metadata、tool output、CloudWatch log 検索、結果メモに同じ run id を入れる。

## 5. Load generator EC2 の決め方

### 5.1 最初の推奨

初回は次でよい。

| 項目 | 値 |
| --- | --- |
| instance type | `c7i.large` |
| OS | Amazon Linux 2023 |
| network | public subnet |
| access | SSM Session Manager |
| lifecycle | 試験後 terminate |

500 concurrent streams で EC2 側が詰まる場合は、`c7i.xlarge` へ上げるか、2 台に分散する。

### 5.2 EC2 が bottleneck かどうかの見方

負荷試験中に EC2 上で見るもの:

```bash
top
free -m
ss -s
ulimit -n
```

目安:

| 状態 | 判断 |
| --- | --- |
| CPU が 80-90% に張り付く | load generator が詰まっている可能性が高い |
| memory が枯れる | instance size または tool の実装を見直す |
| open files が上限に近い | `ulimit -n` と systemd limit を見直す |
| client timeout が増えるが backend metrics は余裕 | network / load generator 側を疑う |
| EC2 は余裕、backend CPU / DB connection が詰まる | target 側の bottleneck として扱う |

### 5.3 3000 spike の考え方

3000 spike は 1 台 EC2 にこだわらない。

例:

- EC2 3 台
- 各 EC2 が 1000 users / 1000 streams を担当
- 同じ run id を使う
- user token file は重複しないように分割する

複数台に分けると、load generator の CPU / network 上限に引っ張られにくくなる。

## 6. 500 user scenario の作り方

### 6.1 役割分担

500 users 全員が同じことを同時にする必要はない。実際の使い方に近づけるため、役割を分ける。

例:

| group | 人数 | 動き |
| --- | ---: | --- |
| home viewers | 300 | `SubscribeMyMatchmakingStatus` を開いたままにする |
| match starters | 200 | `StartMatchmakingV2` を 5 分以内に 1 回呼ぶ |
| waiting viewers | match starters の一部 | `SubscribeWaitingUserCount` も開く |
| chat users | match 成立後の一部 | `ListParties` / `SendPartyMessage` を呼ぶ |

高負荷ピークでは、500 users 全員を match starters にして 1-3 分以内に start させる。

### 6.2 なぜ user を分けるか

user を分けることで、次が現実に近くなる。

- user ごとの matchmaking status update
- waiting pool の人数
- worker が処理する user 数
- party / party_membership の作成数
- stream event の配送先数
- chat room の分散

同じ user の連打では、これらがほぼ再現できない。

## 7. Tool の使い分け

### 7.1 結論

今回の主ツールは、repo 内に Go 製の負荷試験 runner を追加して使う。

理由は、Meshica の重要 API が Connect の server streaming RPC だからである。`StartMatchmakingV2` は request を送って終わりではなく、stream を開いたまま match 成立 response を待つ。`SubscribeMyMatchmakingStatus` も home 画面相当の stream を維持する。そのため、単純な HTTP request generator だけでは実際の user journey を再現しにくい。

使い分けは次の通り。

| tool | 今回の位置付け | 使う場面 | 使わない場面 |
| --- | --- | --- | --- |
| Go loadtest runner | 主ツール | 500 users / stream / match journey / chat 連携 | なし |
| `backend/src/cmd/matchmaking-client` | 疎通確認用 | 1 user smoke、手動 debug | 500 users 並列試験 |
| k6 | 補助 | REST 風 HTTP endpoint、軽い scenario report | Connect server streaming の本命試験 |
| vegeta | 補助 | `/health` や unary HTTP の単純 RPS | user ごとの状態を持つ matchmaking |
| ghz | 補助候補 | protobuf/gRPC unary の単体測定 | Connect server streaming の end-to-end |

初回は次の順に使う。

1. `backend/src/cmd/matchmaking-client` で 1 user の `StartMatchmakingV2` と `SubscribeMyMatchmakingStatus` を確認する。
2. Go loadtest runner で 10 users smoke を実行する。
3. Go loadtest runner で 50 / 500 users に増やす。
4. 必要になった API 単体測定だけ k6 / vegeta / ghz を足す。

### 7.2 なぜ k6 / vegeta を主ツールにしないか

vegeta は HTTP request を一定 rate で投げる用途に強い。`/health`、単純な unary endpoint、固定 payload の RPS 測定には使える。ただし、次のような Meshica 固有の状態遷移は表現しにくい。

- user ごとに異なる `Authorization: Bearer <user_id>` を持つ。
- 500 users がそれぞれ stream を開き続ける。
- `StartMatchmakingV2` stream の response を待って party id を取り出す。
- match 後に `ListParties` / `SendPartyMessage` へ進む。
- user ごとの成功 / timeout / stream close reason を集計する。

k6 は scenario 管理と report が強い。ただし今回の主経路は Connect の generated client を使った server streaming RPC であり、Go の generated client を直接使う方が実装が単純で、実アプリの通信に近い。k6 は後から HTTP API の補助測定に使う。

したがって、負荷試験の本体は Go で書く。

### 7.3 Go loadtest runner の実装方針

新しい command を追加する。

```text
backend/src/cmd/loadtest-runner
```

この runner は、既存の [backend/src/cmd/matchmaking-client/main.go](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/backend/src/cmd/matchmaking-client/main.go) と同じく generated Connect client を使う。ただし、1 user 手動実行ではなく、複数 user を並列に動かして metric を集計する。

起動例:

```bash
go run ./src/cmd/loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-500.json \
  --scenario smoke \
  --users 10 \
  --status-streams 10 \
  --start-users 10 \
  --ramp-up 30s \
  --duration 2m \
  --run-id loadtest-20260504-smoke
```

500 users high peak:

```bash
go run ./src/cmd/loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-500.json \
  --scenario high-peak \
  --users 500 \
  --status-streams 500 \
  --start-users 500 \
  --ramp-up 1m \
  --duration 10m \
  --run-id loadtest-20260504-500-high-peak
```

`users-file` は DB に seed 済みの user id を持つ。

```json
[
  {
    "user_id": "00000000-0000-0000-0000-000000000001",
    "authorization": "Bearer 00000000-0000-0000-0000-000000000001"
  },
  {
    "user_id": "00000000-0000-0000-0000-000000000002",
    "authorization": "Bearer 00000000-0000-0000-0000-000000000002"
  }
]
```

runner は次を行う。

1. `users-file` を読む。
2. user ごとに goroutine を立てる。
3. 指定人数分の `SubscribeMyMatchmakingStatus` stream を開く。
4. 指定人数分の `StartMatchmakingV2` stream を ramp-up 内に分散して開始する。
5. `StartMatchmakingV2` stream の最初の response、party id 返却、stream close、error、timeout を記録する。
6. match 成立後、必要に応じて `ListParties` / `ListPartyParticipants` / `SendPartyMessage` を呼ぶ。
7. 最後に JSON と CSV で summary を出す。

最初の実装で対応する scenario は 3 つでよい。

| scenario | 目的 | 動作 |
| --- | --- | --- |
| `smoke` | 疎通確認 | 1-10 users、status stream、start-v2 |
| `baseline` | 基準値 | 50 users、status stream、10-20 users start |
| `high-peak` | 昼ピーク | 500 users、500 status streams、500 users start |

### 7.4 Go loadtest runner のコード骨子

`StartMatchmakingV2` は既存 `matchmaking-client` と同じ呼び方でよい。違いは、user ごとに goroutine で実行し、latency と結果を channel に流す点である。

```go
type UserToken struct {
    UserID        string `json:"user_id"`
    Authorization string `json:"authorization"`
}

type StartResult struct {
    UserID      string
    StartedAt   time.Time
    FirstByteAt *time.Time
    ClosedAt    time.Time
    PartyID     string
    Err         error
}

func runStartV2(
    ctx context.Context,
    client matchmakingv1connect.MatchmakingServiceClient,
    user UserToken,
    latitude float64,
    longitude float64,
) StartResult {
    startedAt := time.Now()
    req := connect.NewRequest(&matchmakingv1.StartMatchmakingV2Request{
        Latitude:  latitude,
        Longitude: longitude,
    })
    req.Header().Set("Authorization", user.Authorization)

    stream, err := client.StartMatchmakingV2(ctx, req)
    if err != nil {
        return StartResult{UserID: user.UserID, StartedAt: startedAt, ClosedAt: time.Now(), Err: err}
    }

    var firstByteAt *time.Time
    var partyID string
    for stream.Receive() {
        now := time.Now()
        if firstByteAt == nil {
            firstByteAt = &now
        }
        if stream.Msg().GetPartyId() != "" {
            partyID = stream.Msg().GetPartyId()
        }
    }
    if err := stream.Err(); err != nil {
        return StartResult{UserID: user.UserID, StartedAt: startedAt, FirstByteAt: firstByteAt, ClosedAt: time.Now(), PartyID: partyID, Err: err}
    }
    return StartResult{UserID: user.UserID, StartedAt: startedAt, FirstByteAt: firstByteAt, ClosedAt: time.Now(), PartyID: partyID}
}
```

`SubscribeMyMatchmakingStatus` は一定時間 stream を維持し、受信件数と disconnect reason を記録する。

```go
type StreamResult struct {
    UserID       string
    OpenedAt     time.Time
    ClosedAt     time.Time
    MessageCount int
    Err          error
}

func runStatusStream(
    ctx context.Context,
    client matchmakingv1connect.MatchmakingServiceClient,
    user UserToken,
) StreamResult {
    openedAt := time.Now()
    req := connect.NewRequest(&matchmakingv1.SubscribeMyMatchmakingStatusRequest{})
    req.Header().Set("Authorization", user.Authorization)

    stream, err := client.SubscribeMyMatchmakingStatus(ctx, req)
    if err != nil {
        return StreamResult{UserID: user.UserID, OpenedAt: openedAt, ClosedAt: time.Now(), Err: err}
    }

    count := 0
    for stream.Receive() {
        count++
    }
    return StreamResult{
        UserID:       user.UserID,
        OpenedAt:     openedAt,
        ClosedAt:     time.Now(),
        MessageCount: count,
        Err:          stream.Err(),
    }
}
```

runner の main は、まずこの程度でよい。

```go
func main() {
    cfg := parseFlags()
    users := loadUsers(cfg.UsersFile)
    client := matchmakingv1connect.NewMatchmakingServiceClient(http.DefaultClient, cfg.BaseURL)

    ctx, cancel := context.WithTimeout(context.Background(), cfg.Duration)
    defer cancel()

    results := make(chan any, cfg.Users*2)

    for _, user := range users[:cfg.StatusStreams] {
        go func(user UserToken) {
            results <- runStatusStream(ctx, client, user)
        }(user)
    }

    for i, user := range users[:cfg.StartUsers] {
        delay := time.Duration(i) * cfg.RampUp / time.Duration(cfg.StartUsers)
        go func(user UserToken, delay time.Duration) {
            timer := time.NewTimer(delay)
            defer timer.Stop()
            select {
            case <-ctx.Done():
                return
            case <-timer.C:
                results <- runStartV2(ctx, client, user, cfg.Latitude, cfg.Longitude)
            }
        }(user, delay)
    }

    summary := collectUntilDone(ctx, results)
    printSummary(summary)
}
```

### 7.5 集計する metric

runner は最低限この metric を出す。

| metric | 意味 |
| --- | --- |
| `start_v2_count` | `StartMatchmakingV2` 実行数 |
| `start_v2_success_count` | stream が error なしで閉じた数 |
| `start_v2_error_count` | Connect error / timeout 数 |
| `start_v2_first_response_p50/p90/p95/p99` | stream 開始から最初の response まで |
| `start_v2_total_p50/p90/p95/p99` | stream 開始から close まで |
| `start_v2_party_id_count` | party id を受け取った数 |
| `status_stream_open_count` | status stream 開始数 |
| `status_stream_error_count` | status stream error 数 |
| `status_stream_message_count` | status stream 受信 message 数 |

出力例:

```json
{
  "run_id": "loadtest-20260504-500-high-peak",
  "scenario": "high-peak",
  "users": 500,
  "status_streams": 500,
  "start_users": 500,
  "start_v2": {
    "count": 500,
    "success": 493,
    "errors": 7,
    "first_response_ms": {"p50": 120, "p90": 420, "p95": 780, "p99": 1800},
    "total_ms": {"p50": 5200, "p90": 9200, "p95": 13000, "p99": 28000},
    "party_id_count": 480
  },
  "status_stream": {
    "opened": 500,
    "errors": 3,
    "messages": 2400
  }
}
```

### 7.6 EC2 上での実行方法

EC2 では repo を `git clone` しない。Mac で Linux binary を build し、S3 経由で load generator EC2 に配布する。

理由:

- private repo の GitHub credentials を EC2 に置かない。
- EC2 上で Go toolchain / dependency download を必須にしない。
- 負荷試験時に必要な file を `loadtest-runner` binary と `users-file` だけに絞る。

前提:

- load generator EC2 は Terraform で作成済み。
- load-test Go API ECS service は `loadtest_go_desired_count=1` で起動済み。
- dev Aurora に load test users が seed 済み。
- artifact 配布用 S3 bucket / prefix が決まっている。
- load generator EC2 role に、その S3 prefix への `s3:GetObject` 権限がある。

この手順の変数例:

```bash
export AWS_REGION="ap-northeast-1"
export LOADTEST_ARTIFACT_BUCKET="<your-artifact-bucket>"
export LOADTEST_ARTIFACT_PREFIX="meshica/loadtest/dev"
```

#### Step 1: Mac で Terraform output を確認する

```bash
terraform -chdir=infra/env/dev output -raw loadtest_api_internal_url
terraform -chdir=infra/env/dev output -raw loadtest_generator_instance_id
terraform -chdir=infra/env/dev output -raw loadtest_generator_ssm_start_session_command
```

`loadtest_api_internal_url` は EC2 上で `LOADTEST_API_BASE_URL` として使う。

#### Step 2: load-test Go API service を起動する

まだ起動していない場合だけ実行する。

```bash
terraform -chdir=infra/env/dev apply \
  -var='enable_loadtest_generator_ec2=true' \
  -var='loadtest_go_desired_count=1'
```

#### Step 3: dev Aurora に load test users を seed する

ローカル DB に作った users は dev Aurora には存在しない。dev で runner を動かす前に、dev Aurora にも同じ `44444444-...-000000000001` から `...000000000500` の users を作る。

seed SQL はこれを使う。

```text
backend/scripts/seed-loadtest-users-local.sql
```

dev Aurora への接続方法は環境の運用に合わせる。SQL を実行した後、次で 500 件あることを確認する。

```sql
SELECT COUNT(*)
FROM users
WHERE organization_id = '11111111-1111-1111-1111-111111111144';
```

期待値:

```text
500
```

再実行時は、同じ SQL が `match_making_status = 'none'` に戻す。過去 run の party / membership が残っている場合は、後述の cleanup を先に実行する。

#### Step 4: Mac で loadtest-runner を Linux binary にする

`c7i.large` は x86_64 なので `GOARCH=amd64` にする。

```bash
cd /Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/backend

GOOS=linux GOARCH=amd64 go build \
  -o /tmp/loadtest-runner \
  ./src/cmd/loadtest-runner
```

users-file も `/tmp` に置く。

```bash
cp loadtest-users-local.json /tmp/loadtest-users-local.json
```

#### Step 5: Mac から S3 に upload する

```bash
aws s3 cp /tmp/loadtest-runner \
  "s3://${LOADTEST_ARTIFACT_BUCKET}/${LOADTEST_ARTIFACT_PREFIX}/loadtest-runner" \
  --region "${AWS_REGION}"

aws s3 cp /tmp/loadtest-users-local.json \
  "s3://${LOADTEST_ARTIFACT_BUCKET}/${LOADTEST_ARTIFACT_PREFIX}/loadtest-users-local.json" \
  --region "${AWS_REGION}"
```

#### Step 6: Mac から SSM で EC2 に入る

Terraform output のコマンドを使う。

```bash
aws ssm start-session \
  --target "$(terraform -chdir=infra/env/dev output -raw loadtest_generator_instance_id)" \
  --region ap-northeast-1
```

#### Step 7: EC2 上で artifact を download する

EC2 の shell で実行する。

```bash
export AWS_REGION="ap-northeast-1"
export LOADTEST_ARTIFACT_BUCKET="<your-artifact-bucket>"
export LOADTEST_ARTIFACT_PREFIX="meshica/loadtest/dev"

aws s3 cp \
  "s3://${LOADTEST_ARTIFACT_BUCKET}/${LOADTEST_ARTIFACT_PREFIX}/loadtest-runner" \
  ./loadtest-runner \
  --region "${AWS_REGION}"

aws s3 cp \
  "s3://${LOADTEST_ARTIFACT_BUCKET}/${LOADTEST_ARTIFACT_PREFIX}/loadtest-users-local.json" \
  ./loadtest-users-local.json \
  --region "${AWS_REGION}"

chmod +x ./loadtest-runner
```

確認:

```bash
ls -lh ./loadtest-runner ./loadtest-users-local.json
./loadtest-runner --help
```

`aws s3 cp` が `AccessDenied` になる場合は、load generator EC2 role に対象 S3 prefix の `s3:GetObject` がない。

#### Step 8: EC2 から load-test API の health check を行う

Terraform output の `loadtest_api_internal_url` を設定する。

```bash
export LOADTEST_API_BASE_URL="<terraform output -raw loadtest_api_internal_url の値>"

curl -i "${LOADTEST_API_BASE_URL}/health"
```

期待:

```text
HTTP/1.1 200
```

ここが通らない場合は、次を確認する。

- load-test Go API ECS service の desired count が `1` 以上か。
- target group が healthy か。
- EC2 に `loadtest_generator_security_group_id` が付いているか。
- loadtest internal ALB の SG が EC2 SG からの `80` を許可しているか。

#### Step 9: 1 user status stream smoke

```bash
./loadtest-runner \
  --base-url "${LOADTEST_API_BASE_URL}" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-status-smoke \
  --users 1 \
  --status-streams 1 \
  --start-users 0 \
  --duration 20s \
  --run-id dev-status-smoke-001
```

期待:

```json
"status_stream": {
  "opened": 1,
  "success": 1,
  "errors": 0
}
```

#### Step 10: 50 users StartMatchmakingV2 smoke

実行前に test users の状態を clean にする。seed SQL を再実行するか、cleanup SQL を実行してから行う。

```bash
./loadtest-runner \
  --base-url "${LOADTEST_API_BASE_URL}" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-start-v2-50 \
  --users 50 \
  --status-streams 0 \
  --start-users 50 \
  --ramp-up 10s \
  --duration 120s \
  --run-id dev-start-v2-50-001
```

期待:

```json
"start_v2": {
  "count": 50,
  "success": 50,
  "errors": 0,
  "party_id_count": 50
}
```

`party_id_count` が `50` 未満なら、match-worker / Python ML service / DB / timeout を確認する。

#### Step 11: 500 users StartMatchmakingV2

50 users が通った後だけ実施する。

```bash
./loadtest-runner \
  --base-url "${LOADTEST_API_BASE_URL}" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-start-v2-500 \
  --users 500 \
  --status-streams 0 \
  --start-users 500 \
  --ramp-up 60s \
  --duration 180s \
  --run-id dev-start-v2-500-001
```

見る値:

- `start_v2.success`
- `start_v2.errors`
- `start_v2.party_id_count`
- `start_v2.first_response_ms.p95`
- `start_v2.first_response_ms.p99`
- ECS Go loadtest service CPU / memory
- match-worker CPU / memory
- Python service CPU / memory
- Aurora CPU / connections

#### Step 12: 500 users + status stream

最後に、home 画面の stream 維持も含める。

```bash
./loadtest-runner \
  --base-url "${LOADTEST_API_BASE_URL}" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-start-v2-500-status \
  --users 500 \
  --status-streams 500 \
  --start-users 500 \
  --ramp-up 60s \
  --duration 180s \
  --run-id dev-start-v2-500-status-001
```

見る値:

- `status_stream.opened`
- `status_stream.success`
- `status_stream.errors`
- `status_stream.message_count`
- `start_v2.party_id_count`
- ALB target 5xx
- Go ECS task connection / CPU / memory

#### Step 13: 結果を保存する

runner の JSON は file に残す。

```bash
./loadtest-runner ... | tee "result-dev-start-v2-500-001.json"
```

Mac に持ち帰る場合は S3 に upload する。

```bash
aws s3 cp result-dev-start-v2-500-001.json \
  "s3://${LOADTEST_ARTIFACT_BUCKET}/${LOADTEST_ARTIFACT_PREFIX}/results/result-dev-start-v2-500-001.json" \
  --region "${AWS_REGION}"
```

#### Step 14: cleanup する

test organization に限定して戻す。

```sql
DELETE FROM party_memberships
WHERE user_id IN (
  SELECT id
  FROM users
  WHERE organization_id = '11111111-1111-1111-1111-111111111144'
);

DELETE FROM parties
WHERE id NOT IN (
  SELECT DISTINCT party_id
  FROM party_memberships
);

UPDATE users
SET match_making_status = 'none'
WHERE organization_id = '11111111-1111-1111-1111-111111111144';
```

試験後は load-test Go API と EC2 も止める。

```bash
terraform -chdir=infra/env/dev apply \
  -var='enable_loadtest_generator_ec2=false' \
  -var='loadtest_go_desired_count=0'
```

必要なら S3 artifact も削除する。

```bash
aws s3 rm "s3://${LOADTEST_ARTIFACT_BUCKET}/${LOADTEST_ARTIFACT_PREFIX}/" \
  --recursive \
  --region "${AWS_REGION}"
```

### 7.6.1 S3 権限がない場合

現状の load generator EC2 role は SSM 権限だけで作っている。S3 経由で binary を配布するには、対象 S3 prefix への read 権限を追加する。

必要な最小権限:

```json
{
  "Effect": "Allow",
  "Action": ["s3:GetObject"],
  "Resource": "arn:aws:s3:::<your-artifact-bucket>/meshica/loadtest/dev/*"
}
```

runner の結果を EC2 から S3 に upload するなら、同じ prefix に `s3:PutObject` も必要である。

```json
{
  "Effect": "Allow",
  "Action": ["s3:GetObject", "s3:PutObject"],
  "Resource": "arn:aws:s3:::<your-artifact-bucket>/meshica/loadtest/dev/*"
}
```

S3 権限をまだ足していない場合は、先に Terraform で EC2 role にこの policy を追加してから Step 5 に進む。

### 7.6.2 repo clone 方式を使う場合

repo clone 方式も可能だが、GitHub credentials を EC2 に置く必要があるため初回は推奨しない。

使う場合の手順:

```bash
sudo dnf install -y git
git clone <repo-url>
cd fresh26-team-k/backend
```

この場合も、実行する scenario と確認項目は Step 8 以降と同じである。

### 7.7 ghz

`ghz` は API 単体の latency / RPS 測定に向いている。

使う場面:

- `GetMyMatchmakingStatus` の単純な latency
- unary gRPC の限界把握

注意:

- streaming RPC と mobile に近い user journey は表現しづらい。
- user ごとの token ローテーションや match 後の chat 導線は独自 client の方が扱いやすい。

### 7.8 独自 Go load client

Meshica の本命は独自 Go load client が向いている。

理由:

- public proto / generated client を使える
- user ごとの token を扱いやすい
- server streaming RPC を保持しやすい
- `StartMatchmakingV2` 後に stream event を待ち、`ListParties` / chat へ進む flow を書ける
- run id や virtual user id を metadata に入れやすい

初回実施では、まず小さい独自 client を作るのがよい。

### 7.9 k6

k6 は report / scenario 管理が強い。HTTP endpoint や simple gRPC には便利だが、今回の server streaming と mobile journey をどこまで自然に書けるかは事前確認が必要。

### 7.10 vegeta

vegeta は軽量な HTTP load generator として使う。

使う場面:

- `/health` の RPS 確認
- ALB 経由の単純な到達確認
- unary Connect endpoint に対する固定 payload の単純 load

使わない場面:

- `StartMatchmakingV2` の stream を待つ試験
- `SubscribeMyMatchmakingStatus` の同時接続試験
- 500 distinct users の状態遷移を伴う end-to-end 試験

## 8. 初回の具体的な実施順

### Step 0: 実施前確認

次が未確定なら試験を始めない。

- 対象環境
- endpoint
- test organization
- test users
- token 準備方法
- cleanup 方法
- 手動停止担当
- 許容する最大負荷
- 実施時間帯

### Step 1: 10 users smoke

目的は疎通確認であり、性能評価ではない。

実施内容:

- 10 users が `SubscribeMyMatchmakingStatus` を開く
- 10 users が `GetMyMatchmakingStatus` を呼ぶ
- 3-10 users が `StartMatchmakingV2` を呼ぶ
- match 成立後に `ListParties` を呼ぶ

合格:

- auth が通る
- stream が開く
- start が成功する
- worker が動く
- party が作られる
- log / metrics で run id を追える

### Step 2: 50 users baseline

目的は通常時の基準値を作ること。

実施内容:

- 50 users
- 50 status streams
- 10-20 users が 5 分内に start
- 一部が chat API を呼ぶ

見るもの:

- API p50 / p95 / p99
- worker cycle duration
- stream disconnect
- DB connection
- ECS CPU / memory

### Step 3: 500 users realistic peak

目的は現実的な昼ピークを見ること。

実施内容:

- 500 users
- 300-500 status streams
- 100-200 users が 5 分内に start
- waiting users は waiting count stream を開く
- match 後に party / message API を呼ぶ

見るもの:

- `StartMatchmakingV2` p95 / p99
- match 成立通知 p95
- worker が 10 秒以内に処理できるか
- stream disconnect rate
- 5xx / timeout
- DB connection pool

### Step 4: 500 users high peak

目的は 500 人が短時間に集中したときの余裕を見ること。

実施内容:

- 500 users
- 500 status streams
- 500 users が 1-3 分内に start

見るもの:

- API saturation point
- worker cycle duration
- ML call latency
- DB lock / connection
- task restart

### Step 5: 3000 spike

目的は異常集中時の壊れ方と復旧を見ること。

実施条件:

- smoke / baseline / 500 peak が完了している
- 実施承認がある
- cost と停止条件が決まっている
- 必要なら load generator を複数台に分ける

実施内容:

- 3000 test users
- 1 分以内に `StartMatchmakingV2`
- 必要に応じて 3000 status streams

合格の考え方:

- すべてが高速成功する必要はない
- 5xx / timeout / rate limit / queueing が観測できる
- ECS / DB が壊れ続けない
- 負荷停止後に自然復旧する

## 9. Stop condition

次のどれかが起きたら、その run は停止する。

| 条件 | 対応 |
| --- | --- |
| 5xx rate が 5% を超えて継続 | 負荷停止 |
| timeout rate が 5% を超えて継続 | 負荷停止 |
| ECS task restart が発生 | 負荷停止して原因確認 |
| Aurora CPU が 90% 以上で継続 | 負荷停止 |
| DB connection が上限に張り付く | 負荷停止 |
| test data 以外に影響が出た疑い | 即停止 |
| security alert が出た | 即停止して関係者に連絡 |

初回は conservative に止める。限界まで攻めるのは、観測と復旧手順が固まってからにする。

## 10. 結果の残し方

run ごとに次を残す。

```text
run id:
date:
environment:
load generator:
scenario:
users:
streams:
duration:
tool:

results:
- StartMatchmakingV2 p50/p90/p95/p99:
- match notification p95:
- worker cycle p95:
- stream disconnect rate:
- 5xx rate:
- timeout rate:
- ECS CPU/memory:
- Aurora CPU/connections:

finding:
- 

next action:
- 
```

結果は issue、PR comment、または `docs/exec-plans/active/2026-05-04-load-testing.md` の進捗メモにリンクする。

## 11. 初回実施で作るとよいもの

初回は完璧な負荷基盤を作らない。次の 3 つがあればよい。

1. test user / token を作る script
2. 10 / 50 / 500 users を動かせる小さい Go load client
3. run 結果を保存する template

その後、必要に応じて `ghz` や k6 を足す。

## 12. よくある誤解

### 12.1 500 request と 500 users は同じではない

同じではない。Meshica の matching は user state を持つため、500 users を再現するには distinct user が必要である。

### 12.2 EC2 が高性能なら正しい負荷試験になるわけではない

高性能な EC2 は load generator bottleneck を避けるのに役立つが、scenario が現実とずれていれば意味が薄い。まず user journey を正しく作る。

### 12.3 最初から 3000 spike をやらない

3000 spike は最後に行う。smoke と baseline で観測できない状態のまま spike を実行すると、失敗しても原因がわからない。

### 12.4 平均 latency だけ見ない

昼ピークでは p95 / p99、timeout、stream disconnect、worker cycle、DB connection を見る。平均 latency が低くても、一部 user が長く待つなら体験は悪い。
