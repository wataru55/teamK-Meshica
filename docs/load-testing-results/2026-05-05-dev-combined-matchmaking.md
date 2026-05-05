# 2026-05-05 Dev Combined Matchmaking Load Test

- Status: Running
- Environment: dev
- Target: load-test Go API
- RPCs: `SubscribeMyMatchmakingStatus`, `StartMatchmakingV2`
- Tool: `backend/src/cmd/loadtest-runner`
- Load generator: `meshica-dev-loadtest-generator`
- Endpoint: internal ALB `loadtest_api_internal_url`
- Test users: `44444444-4444-4444-4444-000000000001` - `44444444-4444-4444-4444-000000000500`

## Purpose

Home 画面で `SubscribeMyMatchmakingStatus` stream を張っている users が、同時期に `StartMatchmakingV2` を実行するピーク時の複合負荷を確認する。

この試験は、status polling read、match start stream、match worker による party 作成、Aurora read/write が同時に発生する状態を見る。

## Scenario Definition

`dev-combined-status200-start-v2-200` は次の user 行動を想定する。

- 200 users が Home 画面を開き、`SubscribeMyMatchmakingStatus` stream を維持している。
- 同じ 200 users が 30 秒間に分散して match button を押し、`StartMatchmakingV2` stream を開始する。
- status stream は 300 秒維持する。
- `StartMatchmakingV2` stream は match 成立 response を受けたら終了する。

`--scenario` は結果識別用の label であり、叩く RPC は `--status-streams` と `--start-users` で決まる。

## Preconditions

- load generator EC2 から `curl -i "$LOADTEST_API_BASE_URL/health"` が `200` を返す。
- dev Aurora に load test users が 500 件存在する。
- `loadtest-users-local.json` が EC2 上にある。
- `loadtest-runner` が EC2 上にあり、実行可能である。
- match worker が起動している。
- 200 users combined 実行時点の dev Aurora は `serverless_max_capacity = 2`。
- 500 users combined 実行時点の dev Aurora は `serverless_max_capacity = 3`。

## Command

### 200 Users Combined

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-combined-status200-start-v2-200 \
  --users 200 \
  --status-streams 200 \
  --start-users 200 \
  --ramp-up 30s \
  --duration 300s \
  --run-id dev-combined-status200-start-v2-200-001 \
  | tee result-dev-combined-status200-start-v2-200-001.json
```

### 500 Users Combined

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-combined-status500-start-v2-500 \
  --users 500 \
  --status-streams 500 \
  --start-users 500 \
  --ramp-up 60s \
  --duration 200s \
  --run-id dev-combined-status500-start-v2-500-001 \
  | tee result-dev-combined-status500-start-v2-500-001.json
```

### 500 Users Combined With 5s Match Worker Interval

This run changes `MATCH_WORKER_INTERVAL` from `10s` to `5s`.

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-combined-status500-start-v2-500-worker-5s \
  --users 500 \
  --status-streams 500 \
  --start-users 500 \
  --ramp-up 60s \
  --duration 200s \
  --run-id dev-combined-status500-start-v2-500-worker-5s-001 \
  | tee result-dev-combined-status500-start-v2-500-worker-5s-001.json
```

## Results

### 200 Users Combined

```json
{
  "run_id": "dev-combined-status200-start-v2-200-001",
  "scenario": "dev-combined-status200-start-v2-200",
  "base_url": "<loadtest_api_internal_url>",
  "users": 200,
  "status_streams": 200,
  "start_users": 200,
  "ramp_up_seconds": 30,
  "duration_seconds": 300,
  "started_at": "2026-05-05T01:49:44.013003485Z",
  "finished_at": "2026-05-05T01:54:44.01706681Z",
  "start_v2": {
    "count": 200,
    "success": 200,
    "errors": 0,
    "party_id_count": 200,
    "message_count": 200,
    "first_response_ms": {
      "p50": 10032.982,
      "p90": 10341.768600000001,
      "p95": 10691.152449999994,
      "p99": 15097.64142
    },
    "total_ms": {
      "p50": 10033.031500000001,
      "p90": 10341.8557,
      "p95": 10691.206349999995,
      "p99": 15097.67857
    }
  },
  "status_stream": {
    "opened": 200,
    "success": 200,
    "errors": 0,
    "message_count": 12000,
    "total_ms": {
      "p50": 299999.6665,
      "p90": 300001.8011,
      "p95": 300002.0684,
      "p99": 300002.56889999995
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

### 500 Users Combined

```json
{
  "run_id": "dev-combined-status500-start-v2-500-001",
  "scenario": "dev-combined-status500-start-v2-500",
  "base_url": "<loadtest_api_internal_url>",
  "users": 500,
  "status_streams": 500,
  "start_users": 500,
  "ramp_up_seconds": 60,
  "duration_seconds": 200,
  "started_at": "2026-05-05T02:19:05.406425103Z",
  "finished_at": "2026-05-05T02:22:25.415607736Z",
  "start_v2": {
    "count": 500,
    "success": 500,
    "errors": 0,
    "party_id_count": 500,
    "message_count": 500,
    "first_response_ms": {
      "p50": 10172.496500000001,
      "p90": 15489.2518,
      "p95": 16191.356199999997,
      "p99": 18127.58432
    },
    "total_ms": {
      "p50": 10172.534,
      "p90": 15489.3003,
      "p95": 16191.395699999995,
      "p99": 18127.627269999997
    }
  },
  "status_stream": {
    "opened": 500,
    "success": 500,
    "errors": 0,
    "message_count": 19806,
    "total_ms": {
      "p50": 199996.501,
      "p90": 200003.45899999997,
      "p95": 200004.87125,
      "p99": 200006.62472999998
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

### 500 Users Combined With 5s Match Worker Interval

```json
{
  "run_id": "dev-combined-status500-start-v2-500-worker-5s-001",
  "scenario": "dev-combined-status500-start-v2-500-worker-5s",
  "base_url": "<loadtest_api_internal_url>",
  "users": 500,
  "status_streams": 500,
  "start_users": 500,
  "ramp_up_seconds": 60,
  "duration_seconds": 200,
  "started_at": "2026-05-05T03:27:45.566717573Z",
  "finished_at": "2026-05-05T03:31:05.57406219Z",
  "start_v2": {
    "count": 500,
    "success": 500,
    "errors": 0,
    "party_id_count": 500,
    "message_count": 500,
    "first_response_ms": {
      "p50": 10011.5785,
      "p90": 12198.731000000002,
      "p95": 15021.022749999998,
      "p99": 16869.977250000004
    },
    "total_ms": {
      "p50": 10011.661,
      "p90": 12198.771200000001,
      "p95": 15021.0666,
      "p99": 16870.16582
    }
  },
  "status_stream": {
    "opened": 500,
    "success": 500,
    "errors": 0,
    "message_count": 19882,
    "total_ms": {
      "p50": 199996.11849999998,
      "p90": 200002.43669999996,
      "p95": 200003.45585,
      "p99": 200005.22668999998
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

## Observations

- `StartMatchmakingV2` は `200 / 200` 成功した。
- `StartMatchmakingV2` の error は `0`。
- `StartMatchmakingV2` は全件 `party_id` を受け取った。
- `SubscribeMyMatchmakingStatus` は `200 / 200` 成功した。
- `SubscribeMyMatchmakingStatus` の error は `0`。
- status stream の `message_count` は `12000`。これは `200 streams * 300 seconds / 5 seconds = 12000` で、期待通り 5 秒ごとに配信できている。
- Aurora CPU utilization は最大約 `65%`。
- Aurora ACUUtilization は最大約 `98%` から `100%`。
- Aurora BufferCacheHitRatio はほぼ `100%`。
- Aurora CommitThroughput は最大約 `105 / sec`。

500 users combined:

- `StartMatchmakingV2` は `500 / 500` 成功した。
- `StartMatchmakingV2` の error は `0`。
- `StartMatchmakingV2` は全件 `party_id` を受け取った。
- `SubscribeMyMatchmakingStatus` は `500 / 500` 成功した。
- `SubscribeMyMatchmakingStatus` の error は `0`。
- status stream の `message_count` は `19806`。理論値は `500 streams * 200 seconds / 5 seconds = 20000` であり、ほぼ期待通りに 5 秒ごとの配信ができている。
- `StartMatchmakingV2` の latency は `p50 10.17s`, `p90 15.49s`, `p95 16.19s`, `p99 18.13s`。
- Aurora CPU utilization は最大約 `80%` から `87.5%` 付近まで上昇し、その後すぐ約 `50%` まで低下した。
- Aurora DatabaseConnections は最大約 `77`。
- Aurora CommitThroughput は最大約 `358 / sec`。
- Aurora CommitLatency は一時的に約 `1.5ms` まで上昇した。

500 users combined with 5s match worker interval:

- `StartMatchmakingV2` は `500 / 500` 成功した。
- `StartMatchmakingV2` の error は `0`。
- `StartMatchmakingV2` は全件 `party_id` を受け取った。
- `SubscribeMyMatchmakingStatus` は `500 / 500` 成功した。
- `SubscribeMyMatchmakingStatus` の error は `0`。
- status stream の `message_count` は `19882`。理論値は `500 streams * 200 seconds / 5 seconds = 20000` であり、ほぼ期待通りに 5 秒ごとの配信ができている。
- `StartMatchmakingV2` の latency は `p50 10.01s`, `p90 12.20s`, `p95 15.02s`, `p99 16.87s`。
- Aurora CPU utilization は最大約 `97.5%` まで上昇した。
- Aurora DatabaseConnections は最大約 `12`。
- Aurora CommitThroughput は最大約 `276 / sec`。
- Aurora CommitLatency は一時的に約 `724.9us` まで上昇した。

## Evaluation

200 users combined は、アプリケーションの結果としては成功である。

- `StartMatchmakingV2` の成功率は `100%`。
- `SubscribeMyMatchmakingStatus` の成功率は `100%`。
- `StartMatchmakingV2` の p95 / p99 は単体 200 users run と比べて大きく悪化していない。
- status stream は 5 秒ごとの message delivery を期待通り維持した。

一方で、Aurora 側は余裕が小さい。

- CPU utilization は約 `65%` で、即時に CPU 飽和しているわけではない。
- ただし ACUUtilization は最大 `98%` から `100%` まで上がっており、dev の `serverless_max_capacity = 2` の上限に近い。
- BufferCacheHitRatio がほぼ `100%` なので、主な問題は disk read ではなく、Aurora Serverless v2 の計算リソース上限または writer に集中する read/write 負荷と見る。

500 users combined も、アプリケーションの結果としては成功である。

- `StartMatchmakingV2` の成功率は `100%`。
- `SubscribeMyMatchmakingStatus` の成功率は `100%`。
- `StartMatchmakingV2` p95 は約 `16.2s`、p99 は約 `18.1s` で、500 users 単体試験より悪化しているが、stream error や timeout は発生していない。
- status stream は 200 秒間維持できた。
- Aurora CPU はピークで高くなったが、張り付き続けず短時間で低下している。
- CommitThroughput と DatabaseConnections は 200 users combined より大きく増えたため、match worker による party 作成と user status 更新がピークを作っている可能性が高い。

この結果から、`serverless_max_capacity = 3` の dev 環境では、500 users combined を一度は正常に処理できたと言える。ただし、`duration = 200s` のため、10 分以上の長時間維持はまだ未確認である。

`MATCH_WORKER_INTERVAL = 5s` の 500 users combined も、アプリケーションの結果としては成功である。

- `StartMatchmakingV2` の成功率は `100%`。
- `SubscribeMyMatchmakingStatus` の成功率は `100%`。
- `MATCH_WORKER_INTERVAL = 10s` と比べて、p90 は `15.49s` から `12.20s` に改善した。
- p95 は `16.19s` から `15.02s` に改善した。
- p99 は `18.13s` から `16.87s` に改善した。
- p50 は `10.17s` から `10.01s` でほぼ同等であり、p50 付近には worker interval 以外の待ち要因が残っている。
- Aurora CPU は最大 `97.5%` まで上昇したため、5s interval は latency を改善する一方で DB CPU peak を上げる trade-off がある。

Comparison:

| Scenario | Worker interval | Start success | Error | p50 | p90 | p95 | p99 | Aurora CPU peak |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 500 users combined | `10s` | `500 / 500` | `0` | `10.17s` | `15.49s` | `16.19s` | `18.13s` | `80% - 87.5%` |
| 500 users combined | `5s` | `500 / 500` | `0` | `10.01s` | `12.20s` | `15.02s` | `16.87s` | `97.5%` |

## Dev And Prod Capacity Comparison

Terraform 上の Aurora 設定は次の通り。

200 users combined 実行時点:

- dev: `serverless_min_capacity = 0`, `serverless_max_capacity = 2`, `instance_count = 1`
- prod: `serverless_min_capacity = 0.5`, `serverless_max_capacity = 2`, `instance_count = 2`

500 users combined 実行時点:

- dev: `serverless_min_capacity = 0`, `serverless_max_capacity = 3`, `instance_count = 1`
- prod: `serverless_min_capacity = 0.5`, `serverless_max_capacity = 3`, `instance_count = 2`

性能上限という意味では、dev と prod は近い。2026-05-05 時点で両環境とも `serverless_max_capacity = 3` に変更したため、writer が使える最大 ACU は同じである。

prod の `instance_count = 2` は主に可用性と failover のための冗長化である。write 性能が単純に 2 倍になるわけではない。

現状の application は Secrets Manager の `DB_HOST` として Aurora cluster endpoint を使うため、通常の DB access は writer endpoint に向く。reader endpoint を明示的に使い分けていない限り、`SubscribeMyMatchmakingStatus` などの read 負荷は自動では reader instance に逃げない。

prod の方が有利な点:

- `serverless_min_capacity = 0.5` のため、低負荷状態からの復帰や cold start に強い。
- `instance_count = 2` のため、failover 耐性が高い。
- reader endpoint を使う設計にすれば、read 分散の余地がある。

prod でも残る懸念:

- `serverless_max_capacity = 3` は dev と同じ。
- writer endpoint に read/write が集中する限り、500 users combined で CPU / connections / commit throughput が上がる傾向は本番でも起きうる。
- 500 users combined は `duration = 200s` では成功したが、10 分以上の継続負荷は未確認である。

## Decision

- 200 users combined は成功。
- 500 users combined も `duration = 200s` では成功。
- `serverless_max_capacity = 3` の dev 環境では、500 users が Home status stream を維持しながら match start するピークを処理できた。
- `MATCH_WORKER_INTERVAL = 5s` は、成功率を維持したまま p90 を `15.49s` から `12.20s` に改善した。
- ただし Aurora CPU peak が `97.5%` まで上がったため、p90 改善と DB headroom の trade-off がある。
- p90 `5s` を目指すには、worker interval 短縮だけでは不足する可能性が高い。`StartMatchmakingV2` watch interval を `1s` に短縮した上で再測定する。
- それでも p90 `5s` に届かない場合は、match 成立時に stream へ即時通知する方式を検討する。
- 次は `StartMatchmakingV2` watch interval `1s` / worker `5s` で 500 users combined を再実行し、latency 改善幅と Aurora CPU の増加幅を確認する。
- 必要に応じて `duration = 600s` で 500 users combined / worker 5s を再実行し、status stream の長時間維持と Aurora の負荷低下後の安定性を確認する。
- 500 users combined の長時間試験でも CPU / ACU が張り付き続ける場合は、reader endpoint 活用、Redis / Valkey 導入、または `serverless_max_capacity = 4` を検討する。
