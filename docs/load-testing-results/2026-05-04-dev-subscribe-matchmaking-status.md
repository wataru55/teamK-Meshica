# 2026-05-04 Dev SubscribeMyMatchmakingStatus Load Test

- Status: Running
- Environment: dev
- Target: load-test Go API
- RPC: `SubscribeMyMatchmakingStatus`
- Tool: `backend/src/cmd/loadtest-runner`
- Load generator: `meshica-dev-loadtest-generator`
- Endpoint: internal ALB `loadtest_api_internal_url`
- Test users: `44444444-4444-4444-4444-000000000001` - `44444444-4444-4444-4444-000000000500`

## Purpose

Home 画面で開かれる `SubscribeMyMatchmakingStatus` server streaming RPC が、同時接続数 50 / 200 / 500 の順に維持できるかを確認する。

この試験では `StartMatchmakingV2` は呼ばない。match worker / Python ML / party 作成ではなく、Go API の streaming connection、DB status read、ALB/ECS の接続維持を主に見る。

## Preconditions

- load generator EC2 から `curl -i "$LOADTEST_API_BASE_URL/health"` が `200` を返す。
- dev Aurora に load test users が 500 件存在する。
- `loadtest-users-local.json` が EC2 上にある。
- `loadtest-runner` が EC2 上にあり、実行可能である。

確認 SQL:

```sql
SELECT COUNT(*)
FROM users
WHERE organization_id = '11111111-1111-1111-1111-111111111144';
```

期待値:

```text
500
```

## Stop Conditions

- `status_stream.errors` が継続して発生する。
- Go loadtest ECS task が restart する。
- ALB 5xx が増える。
- Aurora CPU が 90% 以上で継続する。
- DB connection が上限に張り付く。

## Commands

### 1. 50 Streams Smoke

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-subscribe-status-50 \
  --users 50 \
  --status-streams 50 \
  --start-users 0 \
  --duration 120s \
  --run-id dev-subscribe-status-50-001 \
  | tee result-dev-subscribe-status-50-001.json
```

期待:

```text
status_stream.opened = 50
status_stream.success = 50
status_stream.errors = 0
```

### 2. 200 Streams Baseline

50 streams が成功した後に実行する。

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-subscribe-status-200 \
  --users 200 \
  --status-streams 200 \
  --start-users 0 \
  --duration 180s \
  --run-id dev-subscribe-status-200-001 \
  | tee result-dev-subscribe-status-200-001.json
```

期待:

```text
status_stream.opened = 200
status_stream.success = 200
status_stream.errors = 0
```

### 3. 500 Streams Target

200 streams が成功した後に実行する。

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-subscribe-status-500 \
  --users 500 \
  --status-streams 500 \
  --start-users 0 \
  --duration 300s \
  --run-id dev-subscribe-status-500-001 \
  | tee result-dev-subscribe-status-500-001.json
```

期待:

```text
status_stream.opened = 500
status_stream.success = 500
status_stream.errors = 0
```

## Results

### 50 Streams

```json
{
  "run_id": "dev-subscribe-status-50-001",
  "scenario": "dev-subscribe-status-50",
  "base_url": "<loadtest_api_internal_url>",
  "users": 50,
  "status_streams": 50,
  "start_users": 0,
  "ramp_up_seconds": 30,
  "duration_seconds": 120,
  "started_at": "2026-05-04T09:41:05.554227185Z",
  "finished_at": "2026-05-04T09:43:05.556505461Z",
  "start_v2": {
    "count": 0,
    "success": 0,
    "errors": 0,
    "party_id_count": 0,
    "message_count": 0,
    "first_response_ms": {"p50": 0, "p90": 0, "p95": 0, "p99": 0},
    "total_ms": {"p50": 0, "p90": 0, "p95": 0, "p99": 0}
  },
  "status_stream": {
    "opened": 50,
    "success": 50,
    "errors": 0,
    "message_count": 1200,
    "total_ms": {
      "p50": 120001.3335,
      "p90": 120001.7934,
      "p95": 120001.89645,
      "p99": 120001.94008999999
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

Observations:

- 50 本の `SubscribeMyMatchmakingStatus` stream は 120 秒間維持できた。
- `status_stream.opened = 50`、`success = 50`、`errors = 0` で、stream disconnect / Connect error は発生していない。
- `message_count = 1200`。50 streams で 120 秒間なので、1 stream あたり平均 24 messages。5 秒間隔程度で response を受信しており、handler の polling interval と整合する。
- `total_ms` は p50 / p90 / p95 / p99 がすべて約 120 秒で、指定 duration まで接続維持できている。
- この run では `StartMatchmakingV2` は呼んでいないため、match worker / Python ML / party 作成の負荷は含まない。

### 200 Streams

```json
{
  "run_id": "dev-subscribe-status-200-001",
  "scenario": "dev-subscribe-status-200",
  "base_url": "<loadtest_api_internal_url>",
  "users": 200,
  "status_streams": 200,
  "start_users": 0,
  "ramp_up_seconds": 30,
  "duration_seconds": 180,
  "started_at": "2026-05-04T09:46:35.875106144Z",
  "finished_at": "2026-05-04T09:49:35.878308996Z",
  "start_v2": {
    "count": 0,
    "success": 0,
    "errors": 0,
    "party_id_count": 0,
    "message_count": 0,
    "first_response_ms": {"p50": 0, "p90": 0, "p95": 0, "p99": 0},
    "total_ms": {"p50": 0, "p90": 0, "p95": 0, "p99": 0}
  },
  "status_stream": {
    "opened": 200,
    "success": 200,
    "errors": 0,
    "message_count": 7200,
    "total_ms": {
      "p50": 179999.77899999998,
      "p90": 180001.5003,
      "p95": 180001.88435,
      "p99": 180002.18628
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

Observations:

- 200 本の `SubscribeMyMatchmakingStatus` stream は 180 秒間維持できた。
- `status_stream.opened = 200`、`success = 200`、`errors = 0` で、stream disconnect / Connect error は発生していない。
- `message_count = 7200`。200 streams で 180 秒間なので、1 stream あたり平均 36 messages。5 秒間隔程度で response を受信しており、50 streams run と同じ傾向。
- `total_ms` は p50 / p90 / p95 / p99 がすべて約 180 秒で、指定 duration まで接続維持できている。
- 50 streams から 200 streams に増やしても、runner 観点では error rate は 0% のまま。

### 500 Streams

```json
{
  "run_id": "dev-subscribe-status-500-001",
  "scenario": "dev-subscribe-status-500",
  "base_url": "<loadtest_api_internal_url>",
  "users": 500,
  "status_streams": 500,
  "start_users": 0,
  "ramp_up_seconds": 30,
  "duration_seconds": 300,
  "started_at": "2026-05-04T09:50:39.096466901Z",
  "finished_at": "2026-05-04T09:55:39.103387434Z",
  "start_v2": {
    "count": 0,
    "success": 0,
    "errors": 0,
    "party_id_count": 0,
    "message_count": 0,
    "first_response_ms": {"p50": 0, "p90": 0, "p95": 0, "p99": 0},
    "total_ms": {"p50": 0, "p90": 0, "p95": 0, "p99": 0}
  },
  "status_stream": {
    "opened": 500,
    "success": 500,
    "errors": 0,
    "message_count": 29781,
    "total_ms": {
      "p50": 299996.9375,
      "p90": 300002.36569999997,
      "p95": 300003.80405000004,
      "p99": 300005.49291000003
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

Observations:

- 500 本の `SubscribeMyMatchmakingStatus` stream は 300 秒間維持できた。
- `status_stream.opened = 500`、`success = 500`、`errors = 0` で、stream disconnect / Connect error は発生していない。
- `message_count = 29781`。500 streams で 300 秒間なので、1 stream あたり平均 59.562 messages。5 秒間隔程度で response を受信しており、50 / 200 streams run と同じ傾向。
- `total_ms` は p50 / p90 / p95 / p99 がすべて約 300 秒で、指定 duration まで接続維持できている。
- 500 streams target でも runner 観点の error rate は 0%。

## CloudWatch Checks

各 run の前後で見る。

- ECS service: `meshica-go-loadtest-dev-service`
- Log group: `/ecs/meshica-dev/go-loadtest`
- ALB: `meshica-loadtest-dev-alb`
- Aurora CPU / connections

確認項目:

- Go API 5xx / panic / restart がないか。
- `SubscribeMyMatchmakingStatus` の error log がないか。
- ALB target 5xx が増えていないか。
- Aurora connection が上限に近づいていないか。

確認済み:

- 500 streams run 中の ECS `meshica-go-loadtest-dev-service` は CPU utilization 約 21%、memory utilization 約 3%。
- 500 streams run 中の Aurora `meshica-dev-aurora-cluster-instance-1` は CPU utilization が約 50% から最大約 98% まで上昇。

## Summary

- `SubscribeMyMatchmakingStatus` 単体では、dev load-test Go API + internal ALB 経由で 500 concurrent streams を 5 分間維持できた。
- 50 / 200 / 500 streams のすべてで `status_stream.errors = 0`。
- response 受信数はおおむね 5 秒 interval と整合している。
- Go loadtest ECS task の CPU / memory には余裕がある一方で、500 streams では Aurora CPU が高騰した。`SubscribeMyMatchmakingStatus` は 5 秒 polling で DB read を発生させるため、現時点の主要 bottleneck 候補は Aurora / query pattern。
- この結果は status stream 単体の結果であり、`StartMatchmakingV2`、match worker、Python ML、party 作成、message API の負荷は含まない。

## Aurora CPU Investigation

Performance Insights が見えないため、現時点では application code と CloudWatch metric から原因を推定する。

`SubscribeMyMatchmakingStatus` は stream を開いた後、即時に 1 回 response を返し、その後 `matchmakingPollInterval = 5s` ごとに `sendMyMatchmakingStatus` を実行する。

`sendMyMatchmakingStatus` は 1 回の tick あたり以下の DB access を行う。

- `users` から `match_making_status` を取得する。
- `buddy_status_failures` から対象 user の failure 状態を取得する。
- failure がなければ `buddy_memberships` から buddy 有無を取得する。
- buddy が存在する場合は、同じ `buddy_id` の member 一覧も取得する。

今回の 500 streams run では、おおむね 5 秒ごとに全 stream が status を取りにいくため、最低でも次の read load が発生する。

```text
500 streams / 5 sec = 100 ticks/sec
100 ticks/sec * 3 DB reads = 約 300 reads/sec
```

さらに stream close 時には、各 stream が `buddy_status_failures` の clear を実行するため、500 streams 終了時に `DELETE FROM buddy_status_failures WHERE user_id = $1` が最大 500 回発生しうる。

主要な実装箇所:

- `backend/src/handler/matchmaking.go`
  - `SubscribeMyMatchmakingStatus`
  - `sendMyMatchmakingStatus`
  - `clearBuddyStatusFailureOnSubscribeClose`
- `backend/src/infrastructure/matchmaking/postgres_matchmaking_repository.go`
  - `GetMatchMakingStatusByUserID`
- `backend/src/infrastructure/buddy/postgres_buddy_status_failure_repository.go`
  - `FindByUserID`
  - `ClearByUserID`
- `backend/src/infrastructure/buddy/postgres_buddy_repository.go`
  - `FindByUserID`
  - `FindByID`

Index 状況:

- `users.id` は primary key のため `match_making_status` lookup は index lookup できる。
- `buddy_status_failures.user_id` は primary key のため lookup / delete は index lookup できる。
- `buddy_memberships.user_id` は unique constraint と index がある。
- `buddy_memberships.buddy_id` は primary key `(buddy_id, user_id)` の先頭列なので `WHERE buddy_id = $1` は index を使える。

そのため、現時点の主因は「index 不足による full scan」よりも、「stream 数に比例して DB polling query が増える設計」と見るのが妥当。

## Countermeasures

前提:

- `SubscribeMyMatchmakingStatus` は 5 秒に 1 回 status response を送る仕様を維持する。
- response はその時点の現在 status を返す。
- TTL cache による古い status 返却は今回の第一対応には含めない。

採用する第一対応:

1. Aurora Serverless v2 の `serverless_max_capacity` を `1` から `2` に上げる。
   - 現状の dev は `serverless_max_capacity = 1` で、500 streams run 中に Aurora CPU が最大 98% まで上昇した。
   - `max_capacity = 2` は「常に 2 ACU 課金」ではなく、負荷が上がったときに最大 2 ACU まで使える上限。
   - ランチ時間帯など負荷が高い時間だけ ACU が上がる想定なので、コスト増は限定的になる見込み。
   - Subscribe 以外の `StartMatchmakingV2`、match worker、message API などの DB 負荷にも効く。

2. `SubscribeMyMatchmakingStatus` 用の repository / read model を作り、DB access を減らす。
   - 現状は 1 response を作るために `users`、`buddy_status_failures`、`buddy_memberships` を別々に読んでいる。
   - これを 1 query にまとめ、1 tick あたりの DB read を約 3 query から 1 query に減らす。
   - 5 秒ごとに現在 status を返す仕様は維持できる。
   - TTL cache と違い、古い status を返すリスクを増やさない。

この 2 つを実装した後、500 streams を再実行して Aurora CPU / connections / ReadIOPS / latency を比較する。

優先度順:

1. `SubscribeMyMatchmakingStatus` の polling interval を環境変数化し、dev / 本番で調整できるようにする。
   - 例: 5s から 10s / 15s に伸ばす。
   - 500 streams の概算 read load は 5s なら約 300 reads/sec、15s なら約 100 reads/sec まで下がる。

2. response が変化したときだけ stream に送る。
   - 現状は状態が変わらなくても 5 秒ごとに全 user に同じ response を送る。
   - handler 内で前回送信した `status / buddy_status / buddy_id` を保持し、変化がない tick では `stream.Send` を避ける。
   - ただし DB read 自体は残るため、Aurora CPU 対策としては polling interval 変更や cache と組み合わせる。

3. `sendMyMatchmakingStatus` の DB access を 3 query から 1 query に寄せる。
   - `users`、`buddy_status_failures`、`buddy_memberships` を 1 つの query で取得する read model を作る。
   - 1 tick あたり 3 reads から 1 read に落とせるため、500 streams / 5s では約 300 reads/sec から約 100 reads/sec まで下がる。

4. buddy failure clear を必要な場合だけ実行する。
   - 現状は stream close 時に常に `DELETE` を実行する。
   - stream 中に failure を検知した場合だけ clear する、または user 操作時だけ clear する。
   - 500 streams 終了時の不要 write burst を避けられる。

5. tick に jitter を入れる。
   - 500 streams が短時間に開かれると、5 秒ごとの DB read timing が揃いやすい。
   - stream 開始時に 0-5 秒程度の初回 jitter を入れると、Aurora への瞬間的な read burst を平準化できる。

6. Go の DB connection pool を明示設定する。
   - 現状 `sqlx.Open` 後に `SetMaxOpenConns` / `SetMaxIdleConns` が設定されていない。
   - `database/sql` の default は max open が無制限、max idle が 2 のため、高並列時に connection churn が起きやすい。
   - `DB_MAX_OPEN_CONNS`、`DB_MAX_IDLE_CONNS`、`DB_CONN_MAX_LIFETIME` を env 化して ECS task ごとに上限を制御する。

7. Go process 内の in-memory TTL cache を入れる。
   - `userID -> matchmaking status response` を数秒 TTL で保持する。
   - TTL 内の tick では DB を読まず cache を返す。
   - 追加インフラなしで実装できるため、最初に試す cache としては軽い。
   - ECS task が複数台になると cache は task ごとに分かれるため、強い整合性は期待しない。
   - Home 画面の status 表示で数秒の遅延を許容できるなら有効。

8. ElastiCache / Redis を使った shared cache を検討する。
   - 複数 ECS task で `userID -> matchmaking status / buddy status` を共有したい場合の候補。
   - status 更新時に Redis も更新し、subscribe 側は DB ではなく Redis を読む。
   - Redis pub/sub を使えば、将来的な event-driven 化にもつなげやすい。
   - ただしインフラ追加、運用、障害時の fallback 設計が必要なので、初手ではなく second step とする。

9. 中長期では polling をやめて event-driven にする。
   - status 変更時に Redis pub/sub、Postgres `LISTEN/NOTIFY`、または application 内 broadcaster で該当 user stream に push する。
   - Home 画面の status stream は「一定間隔で DB を読む」より「状態変更イベントを待つ」形の方が 500+ concurrent streams に向いている。

推奨実装順:

1. Aurora Serverless v2 の `serverless_max_capacity` を `1` から `2` に上げる。
2. `SubscribeMyMatchmakingStatus` 用の status read model を 1 query 化する。
3. 500 streams を再実行して Aurora CPU / connection / read IOPS / latency を比較する。
4. まだ Aurora CPU が高い場合は、DB connection pool env 化と close 時の不要 `DELETE` 削減を行う。
5. それでも高い場合は、ElastiCache / Redis shared cache または event-driven push を検討する。

### Cache Strategy

短期対策としては、ElastiCache より Go in-memory TTL cache を先に試す。

理由:

- 追加インフラが不要。
- 実装範囲が Go API 内に閉じる。
- 今回の問題は同時 stream の定期 read が Aurora に集中していることなので、数秒 TTL でも DB read を減らせる可能性が高い。
- 効果が薄い場合でも rollback しやすい。

cache key:

```text
userID
```

cache value:

```text
SubscribeMyMatchmakingStatusResponse 相当
```

TTL 案:

```text
3s - 5s
```

注意点:

- status 更新直後に最大 TTL 秒だけ古い値が返る可能性がある。
- ECS task が複数台ある場合、task 間で cache は共有されない。
- そのため、厳密な即時反映が必要な状態には使いすぎない。

Redis / ElastiCache を使う場合は、次の条件を満たしてから検討する。

- ECS task を複数台に増やす前提がある。
- Go in-memory cache では Aurora CPU が十分下がらない。
- status 更新時に cache invalidation / update できる実装方針が決まっている。
- Redis 障害時に DB fallback するか、status stream を degraded mode にするかを決めている。

## Next Actions

- CloudWatch で同時間帯の Go loadtest ECS CPU / memory、ALB 5xx、Aurora CPU / connections を確認する。
- Aurora 側の追加指標を確認する: `DatabaseConnections`, `DBLoad`, `ReadIOPS`, `WriteIOPS`, `ReadLatency`, `WriteLatency`, `FreeableMemory`, `TempStorageIOPS`, `Deadlocks`, `Lock waits`。
- 可能なら Performance Insights で 500 streams run 時間帯の top SQL / wait event を確認する。
- ALB 側の追加指標を確認する: `HTTPCode_Target_5XX_Count`, `TargetResponseTime`, `ActiveConnectionCount`, `NewConnectionCount`, `RejectedConnectionCount`。
- ECS 側の追加指標を確認する: running task count, task restart, network RX/TX。
- 次の試験として `StartMatchmakingV2` の 50 / 500 users ramp を実施する。
- `StartMatchmakingV2` と `SubscribeMyMatchmakingStatus` を同時に行う combined scenario は、StartMatchmakingV2 単体の結果を確認した後に実施する。
