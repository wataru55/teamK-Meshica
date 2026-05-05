# 2026-05-05 Valkey Impact Summary

- Status: Completed
- Environment: dev
- Target: load-test Go API
- Scenario: 500 users combined
- RPCs: `SubscribeMyMatchmakingStatus`, `StartMatchmakingV2`
- Source result: `docs/load-testing-results/2026-05-05-dev-combined-matchmaking.md`

## Summary

Valkey 導入により、500 users が `SubscribeMyMatchmakingStatus` stream を維持しながら `StartMatchmakingV2` を実行する複合負荷で、マッチング成功率を維持したまま Aurora 負荷と latency が大きく改善した。

結論:

- `StartMatchmakingV2` は `500 / 500` 成功。
- error は `0`。
- runner 上は全件 `party_id` を受け取った。
- DB 上も負荷試験対象 user の `COUNT(DISTINCT user_id)` は `500`。
- p90 latency は `12.20s` から `5.03s` に改善。
- Aurora CPU peak は `97.5%` から `33% - 40%` に低下。
- Aurora DatabaseConnections は約 `77` から約 `10` に低下。
- Deadlocks / DiskQueueDepth は `0`。

## Test Scenario

500 users combined は、次の user 行動を想定した。

- 500 users が Home 画面を開き、`SubscribeMyMatchmakingStatus` stream を維持する。
- 同じ 500 users が 60 秒間に分散して match button を押し、`StartMatchmakingV2` stream を開始する。
- status stream は 200 秒維持する。
- `StartMatchmakingV2` stream は match 成立 response を受けたら終了する。

実行条件:

- `MATCH_WORKER_INTERVAL=5s`
- `StartMatchmakingV2` watch interval は `1s`
- `SubscribeMyMatchmakingStatus` の配信間隔は `5s`
- Valkey は matchmaking status / watch snapshot の read cache として利用
- Aurora は正の datastore のまま

## Before And After

比較対象は、Valkey 導入直前の `MATCH_WORKER_INTERVAL=5s` run と、Valkey 導入後の run である。

| Metric | Before Valkey | After Valkey | Change |
|---|---:|---:|---:|
| StartMatchmakingV2 success | `500 / 500` | `500 / 500` | 維持 |
| StartMatchmakingV2 errors | `0` | `0` | 維持 |
| StartMatchmakingV2 p50 | `10.01s` | `3.02s` | 約 `69.8%` 短縮 |
| StartMatchmakingV2 p90 | `12.20s` | `5.03s` | 約 `58.8%` 短縮 |
| StartMatchmakingV2 p95 | `15.02s` | `5.26s` | 約 `65.0%` 短縮 |
| StartMatchmakingV2 p99 | `16.87s` | `6.04s` | 約 `64.2%` 短縮 |
| Aurora CPU peak | `97.5%` | `33% - 40%` | 約 `59.0%` 低下 |
| Aurora DatabaseConnections | 約 `77` | 約 `10` | 約 `87.0%` 低下 |
| Aurora Deadlocks | `0` | `0` | 維持 |
| Aurora DiskQueueDepth | `0` | `0` | 維持 |

## Valkey After Result

Valkey 導入後の負荷試験結果:

```json
{
  "run_id": "dev-combined-status500-start-v2-500-valkey-001",
  "users": 500,
  "status_streams": 500,
  "start_users": 500,
  "ramp_up_seconds": 60,
  "duration_seconds": 200,
  "start_v2": {
    "count": 500,
    "success": 500,
    "errors": 0,
    "party_id_count": 500,
    "message_count": 500,
    "first_response_ms": {
      "p50": 3024.5065,
      "p90": 5025.0277,
      "p95": 5263.7311,
      "p99": 6041.5612899999915
    }
  },
  "status_stream": {
    "opened": 500,
    "success": 500,
    "errors": 0,
    "message_count": 19833
  }
}
```

Aurora 側の観測:

- CPUUtilization: 最大約 `33% - 40%`
- ACUUtilization: 最大約 `40%`
- DatabaseConnections: 約 `10`
- Deadlocks: `0`
- DiskQueueDepth: `0`
- FreeableMemory: 約 `4.9GB`

## Interpretation

Valkey 導入前は、`SubscribeMyMatchmakingStatus` と `StartMatchmakingV2` watch が Aurora に定期 read し、500 users combined で Aurora CPU peak が `97.5%` まで上がった。

Valkey 導入後は、matchmaking status / watch snapshot の read を Valkey cache に逃がしたことで、Aurora の read 負荷が下がった。結果として Aurora CPU peak と DatabaseConnections が下がり、`StartMatchmakingV2` の p90 latency も `5.03s` まで改善した。

この結果から、Valkey 導入は次の 2 点に効果があったと判断する。

1. Aurora の負荷軽減
2. マッチング成立通知までの latency 改善

## Slide Text

スライドに載せる短い表現:

```text
Valkey 導入により 500人同時マッチング負荷を改善
StartMatchmakingV2 は 500/500 成功、エラー0件
p90 latency は 12.20s -> 5.03s へ約59%短縮
Aurora CPU peak は 97.5% -> 33-40% へ低下
DB connections は約77 -> 約10へ約87%低下
```

さらに短い版:

```text
500人同時マッチングでエラー0件
Valkey 導入により p90 約59%短縮、Aurora CPU peak 約59%低下
```

## Caveats

- この結果は dev 環境の 200 秒 run である。
- 10 分以上の継続負荷は別途確認が必要。
- DatabaseConnections の低下率は SQL query 数そのものの削減率ではない。
- SQL query 数の厳密な削減率を見るには、Performance Insights または application metric が必要。
- Valkey CPU / memory / evictions は継続監視対象にする。
