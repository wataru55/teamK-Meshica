# 2026-05-05 Dev StartMatchmakingV2 Load Test

- Status: Running
- Environment: dev
- Target: load-test Go API
- RPC: `StartMatchmakingV2`
- Tool: `backend/src/cmd/loadtest-runner`
- Load generator: `meshica-dev-loadtest-generator`
- Endpoint: internal ALB `loadtest_api_internal_url`
- Test users: `44444444-4444-4444-4444-000000000001` - `44444444-4444-4444-4444-000000000500`

## Purpose

`StartMatchmakingV2` server streaming RPC が、複数 user の同時マッチ開始に耐えられるかを段階的に確認する。

この試験では `SubscribeMyMatchmakingStatus` は呼ばない。まずは `StartMatchmakingV2` 単体で、API stream、match worker、party 作成、Aurora write/read の挙動を見る。

## Preconditions

- load generator EC2 から `curl -i "$LOADTEST_API_BASE_URL/health"` が `200` を返す。
- dev Aurora に load test users が 500 件存在する。
- `loadtest-users-local.json` が EC2 上にある。
- `loadtest-runner` が EC2 上にあり、実行可能である。
- match worker が起動している。

## Commands

### 1. 10 Users Smoke

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-start-v2-10 \
  --users 10 \
  --status-streams 0 \
  --start-users 10 \
  --ramp-up 5s \
  --duration 120s \
  --run-id dev-start-v2-10-001 \
  | tee result-dev-start-v2-10-001.json
```

### 2. 50 Users

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-start-v2-50 \
  --users 50 \
  --status-streams 0 \
  --start-users 50 \
  --ramp-up 10s \
  --duration 180s \
  --run-id dev-start-v2-50-001 \
  | tee result-dev-start-v2-50-001.json
```

### 3. 48 Users

50 users run で `start_v2:unavailable` が 3 件出たため、最大マッチ人数 4 人で割り切れる 48 users で再実行する。

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-start-v2-48 \
  --users 48 \
  --status-streams 0 \
  --start-users 48 \
  --ramp-up 10s \
  --duration 180s \
  --run-id dev-start-v2-48-001 \
  | tee result-dev-start-v2-48-001.json
```

### 4. 200 Users

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-start-v2-200 \
  --users 200 \
  --status-streams 0 \
  --start-users 200 \
  --ramp-up 30s \
  --duration 300s \
  --run-id dev-start-v2-200-001 \
  | tee result-dev-start-v2-200-001.json
```

### 5. 500 Users

```bash
./loadtest-runner \
  --base-url "$LOADTEST_API_BASE_URL" \
  --users-file ./loadtest-users-local.json \
  --scenario dev-start-v2-500 \
  --users 500 \
  --status-streams 0 \
  --start-users 500 \
  --ramp-up 60s \
  --duration 600s \
  --run-id dev-start-v2-500-001 \
  | tee result-dev-start-v2-500-001.json
```

## Results

### 10 Users Smoke

```json
{
  "run_id": "dev-start-v2-10-001",
  "scenario": "dev-start-v2-10",
  "base_url": "<loadtest_api_internal_url>",
  "users": 10,
  "status_streams": 0,
  "start_users": 10,
  "ramp_up_seconds": 5,
  "duration_seconds": 120,
  "started_at": "2026-05-05T01:14:36.993734682Z",
  "finished_at": "2026-05-05T01:14:52.10963452Z",
  "start_v2": {
    "count": 10,
    "success": 10,
    "errors": 0,
    "party_id_count": 10,
    "message_count": 10,
    "first_response_ms": {
      "p50": 10040.752,
      "p90": 10552.743499999999,
      "p95": 12834.254749999995,
      "p99": 14659.46375
    },
    "total_ms": {
      "p50": 10040.806,
      "p90": 10552.805599999998,
      "p95": 12834.308299999995,
      "p99": 14659.510460000001
    }
  },
  "status_stream": {
    "opened": 0,
    "success": 0,
    "errors": 0,
    "message_count": 0,
    "total_ms": {
      "p50": 0,
      "p90": 0,
      "p95": 0,
      "p99": 0
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

Observations:

- 10 users の `StartMatchmakingV2` は全件成功した。
- `start_v2.count = 10`、`success = 10`、`errors = 0`。
- `party_id_count = 10` なので、全 user が party id を受信できている。
- `message_count = 10` なので、各 stream は 1 回ずつ response を受け取っている。
- p50 は約 10.0 秒、p95 は約 12.8 秒、p99 は約 14.7 秒。
- 10 users smoke としては正常。次は 50 users で Aurora CPU / connections / worker logs を確認する。

### 50 Users

```json
{
  "run_id": "dev-start-v2-50-001",
  "scenario": "dev-start-v2-50",
  "base_url": "<loadtest_api_internal_url>",
  "users": 50,
  "status_streams": 0,
  "start_users": 50,
  "ramp_up_seconds": 10,
  "duration_seconds": 180,
  "started_at": "2026-05-05T01:17:07.766076105Z",
  "finished_at": "2026-05-05T01:18:17.771355944Z",
  "start_v2": {
    "count": 50,
    "success": 47,
    "errors": 3,
    "party_id_count": 47,
    "message_count": 47,
    "first_response_ms": {
      "p50": 10032.724,
      "p90": 10041.2554,
      "p95": 10043.1404,
      "p99": 10045.5988
    },
    "total_ms": {
      "p50": 10032.775,
      "p90": 10041.300599999999,
      "p95": 10043.1937,
      "p99": 10045.68554
    }
  },
  "status_stream": {
    "opened": 0,
    "success": 0,
    "errors": 0,
    "message_count": 0,
    "total_ms": {
      "p50": 0,
      "p90": 0,
      "p95": 0,
      "p99": 0
    }
  },
  "errors": {
    "start_v2:unavailable": 3
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

Observations:

- 50 users の `StartMatchmakingV2` は `47 / 50` 成功した。
- `start_v2.errors = 3` で、error はすべて `start_v2:unavailable`。
- 成功した 47 stream は全て `party_id` を受信できている。
- 成功分の latency は安定しており、p50 / p95 / p99 はすべて約 10 秒。
- 10 users smoke では error がなかったため、50 users で `unavailable` が出た原因を確認する必要がある。

Follow-up checks:

- `/ecs/meshica-dev/go-loadtest` の同時間帯ログで Go API 側の error / panic / upstream disconnect を確認する。
- `meshica-go-loadtest-dev-service` の task restart / target health / CPU / memory を確認する。
- `meshica-loadtest-dev-alb` の `HTTPCode_Target_5XX_Count`、`TargetConnectionErrorCount`、`TargetResponseTime` を確認する。
- match worker logs で party 作成 cycle に error がないか確認する。
- Aurora `DatabaseConnections`、CPU、WriteLatency、Lock waits を確認する。

### 48 Users

```json
{
  "run_id": "dev-start-v2-48-001",
  "scenario": "dev-start-v2-48",
  "base_url": "<loadtest_api_internal_url>",
  "users": 48,
  "status_streams": 0,
  "start_users": 48,
  "ramp_up_seconds": 10,
  "duration_seconds": 180,
  "started_at": "2026-05-05T01:20:22.786753757Z",
  "finished_at": "2026-05-05T01:20:42.504522372Z",
  "start_v2": {
    "count": 48,
    "success": 48,
    "errors": 0,
    "party_id_count": 48,
    "message_count": 48,
    "first_response_ms": {
      "p50": 7543.107,
      "p90": 10037.8269,
      "p95": 10039.04325,
      "p99": 12691.437920000006
    },
    "total_ms": {
      "p50": 7543.201,
      "p90": 10037.8914,
      "p95": 10039.0877,
      "p99": 12691.485160000006
    }
  },
  "status_stream": {
    "opened": 0,
    "success": 0,
    "errors": 0,
    "message_count": 0,
    "total_ms": {
      "p50": 0,
      "p90": 0,
      "p95": 0,
      "p99": 0
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

Observations:

- 48 users の `StartMatchmakingV2` は全件成功した。
- `start_v2.count = 48`、`success = 48`、`errors = 0`。
- `party_id_count = 48` なので、全 user が party id を受信できている。
- p50 は約 7.5 秒、p95 は約 10.0 秒、p99 は約 12.7 秒。
- 50 users run の `start_v2:unavailable = 3` は、最大マッチ人数 4 人で割り切れない人数による余りユーザーが原因だった可能性が高い。
- 今後の `StartMatchmakingV2` 単体試験では、最大マッチ人数 4 人で割り切れる user count を優先する。

### 200 Users

```json
{
  "run_id": "dev-start-v2-200-001",
  "scenario": "dev-start-v2-200",
  "base_url": "<loadtest_api_internal_url>",
  "users": 200,
  "status_streams": 0,
  "start_users": 200,
  "ramp_up_seconds": 30,
  "duration_seconds": 300,
  "started_at": "2026-05-05T01:21:36.223834872Z",
  "finished_at": "2026-05-05T01:22:12.793535837Z",
  "start_v2": {
    "count": 200,
    "success": 200,
    "errors": 0,
    "party_id_count": 200,
    "message_count": 200,
    "first_response_ms": {
      "p50": 10032.5235,
      "p90": 10041.4283,
      "p95": 10052.5249,
      "p99": 15039.7698
    },
    "total_ms": {
      "p50": 10032.565999999999,
      "p90": 10041.475,
      "p95": 10052.58805,
      "p99": 15039.81784
    }
  },
  "status_stream": {
    "opened": 0,
    "success": 0,
    "errors": 0,
    "message_count": 0,
    "total_ms": {
      "p50": 0,
      "p90": 0,
      "p95": 0,
      "p99": 0
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

Observations:

- 200 users の `StartMatchmakingV2` は全件成功した。
- `start_v2.count = 200`、`success = 200`、`errors = 0`。
- `party_id_count = 200` なので、全 user が party id を受信できている。
- p50 は約 10.0 秒、p95 は約 10.1 秒、p99 は約 15.0 秒。
- 200 users でも error は発生していないため、`StartMatchmakingV2` 単体の次段階として 500 users に進める。

### 500 Users

```json
{
  "run_id": "dev-start-v2-500-001",
  "scenario": "dev-start-v2-500",
  "base_url": "<loadtest_api_internal_url>",
  "users": 500,
  "status_streams": 0,
  "start_users": 500,
  "ramp_up_seconds": 60,
  "duration_seconds": 600,
  "started_at": "2026-05-05T01:24:40.791667588Z",
  "finished_at": "2026-05-05T01:25:52.461935996Z",
  "start_v2": {
    "count": 500,
    "success": 500,
    "errors": 0,
    "party_id_count": 500,
    "message_count": 500,
    "first_response_ms": {
      "p50": 10032.841499999999,
      "p90": 10040.183700000001,
      "p95": 15033.9499,
      "p99": 15042.11283
    },
    "total_ms": {
      "p50": 10032.9165,
      "p90": 10040.240899999999,
      "p95": 15033.9866,
      "p99": 15042.1579
    }
  },
  "status_stream": {
    "opened": 0,
    "success": 0,
    "errors": 0,
    "message_count": 0,
    "total_ms": {
      "p50": 0,
      "p90": 0,
      "p95": 0,
      "p99": 0
    }
  },
  "config": {
    "latitude": 35.681236,
    "longitude": 139.767125
  }
}
```

Observations:

- 500 users の `StartMatchmakingV2` は全件成功した。
- `start_v2.count = 500`、`success = 500`、`errors = 0`。
- `party_id_count = 500` なので、全 user が party id を受信できている。
- p50 は約 10.0 秒、p95 は約 15.0 秒、p99 は約 15.0 秒。
- `StartMatchmakingV2` 単体では、500 users target を達成した。
- 次は `SubscribeMyMatchmakingStatus` と `StartMatchmakingV2` を同時に行う combined scenario で、本番に近い DB read + worker write の複合負荷を確認する。

## CloudWatch Checks

各 run の前後で見る。

- ECS service: `meshica-go-loadtest-dev-service`
- ECS service: `meshica-match-worker-dev-service`
- Log group: `/ecs/meshica-dev/go-loadtest`
- Aurora CPU / ServerlessDatabaseCapacity / connections
- Aurora ReadIOPS / WriteIOPS / ReadLatency / WriteLatency

確認項目:

- `start_v2.errors` が増えていないか。
- Go loadtest ECS task が restart していないか。
- match worker が正常に cycle を回しているか。
- party 作成数が期待値と大きくズレていないか。
- Aurora CPU が高止まりしていないか。

## Next Actions

- `StartMatchmakingV2` 単体 500 users は成功した。
- 次は `SubscribeMyMatchmakingStatus` と `StartMatchmakingV2` を同時に行う combined scenario を実施する。
- combined scenario では Aurora CPU / ServerlessDatabaseCapacity / DatabaseConnections / write latency / worker logs を重点的に見る。
