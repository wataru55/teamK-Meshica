# Matchmaking Status Cache Backend Design Doc

- Status: Draft
- Related issue: none
- Target area: `backend`, `infra`
- Exec plan: `../../../docs/exec-plans/active/2026-05-05-matchmaking-status-cache.md`
- Related docs:
  - `../../../docs/load-testing-results/2026-05-05-dev-combined-matchmaking.md`
  - `../../../docs/cost-estimates/2026-05-05-aws-infra-monthly-estimate.md`
- Related code:
  - `backend/src/handler/matchmaking.go`
  - `backend/src/usecase/get_my_matchmaking_status_snapshot.go`
  - `backend/src/usecase/start_matchmaking_v2.go`
  - `backend/src/infrastructure/matchmaking/postgres_matchmaking_repository.go`
  - `backend/src/route/route.go`
  - `infra/env/dev/main.tf`
  - `infra/env/prod/main.tf`

## 1. 目的

Aurora を正、Redis compatible cache を read cache として使い、昼ピーク時の matchmaking status / StartMatchmakingV2 watch による SQL read を減らす。

初期構成は月額 5,000 円程度を目標にし、ElastiCache for Valkey の小さめ single node から始める。Redis/Valkey には永続的な業務データを置かず、cache miss や障害時は Aurora から復元できる設計を正とする。

## 2. 背景と負荷試験結果

2026-05-05 の dev 負荷試験では、500 users が `SubscribeMyMatchmakingStatus` を維持しながら `StartMatchmakingV2` を実行する combined scenario が成功した。

- `StartMatchmakingV2`: `500 / 500` success, error `0`
- worker interval `5s`: p50 `10.01s`, p90 `12.20s`, p95 `15.02s`, p99 `16.87s`
- Aurora CPU peak: 約 `97.5%`
- Aurora commit throughput peak: 約 `276 count/sec`
- DB connections: 約 `12`

p90 `5s` を狙うため、worker interval に加えて `StartMatchmakingV2` watch interval も短縮した。これにより watch read は増えるため、Aurora だけで受け続けるより、status / watch read を cache に逃がす必要性が高くなった。

## 3. 現状の問題

現在、次の read が Aurora に直接入る。

- `SubscribeMyMatchmakingStatus`
  - 5 秒ごとに `GetMyMatchmakingStatusSnapshot` を実行する。
  - 500 concurrent streams の場合、約 `100 read/sec`。
- `StartMatchmakingV2` watch
  - stream を開いた user が party 成立を待つ間、`GetStartMatchmakingV2WatchSnapshot` を実行する。
  - watch interval `1s` の場合、最大 `500 read/sec`。
- worker
  - 5 秒ごとに waiting users を取得し、party / party_memberships / user status を更新する。

これらが同じ Aurora writer endpoint に集中すると、read polling と party 作成 write が同時に走り、CPU headroom が小さくなる。

## 4. 期待する状態

- Aurora は正の永続 store とする。
- Redis/Valkey は現在 status / buddy status / active party id の read cache とする。
- `SubscribeMyMatchmakingStatus` は、原則 Redis/Valkey から現在 status を返す。
- `StartMatchmakingV2` watch は、原則 Redis/Valkey から active party id と status を確認する。
- cache miss、cache 接続失敗、decode 失敗時は Aurora に fallback する。
- DB update が成功した後に cache を更新する。
- cache 更新失敗で user-facing API を失敗させない。
- cache は TTL を持ち、古い値が長時間残らない。

## 5. 採用方針

ElastiCache for Valkey を採用する。

理由:

- Redis protocol compatible で Go client が扱いやすい。
- 小さめ node なら月額 5,000 円程度を狙える。
- Aurora の read polling を減らす用途に合う。
- cache miss 時に Aurora fallback できるため、single node から始めても業務データの喪失にはならない。

初期構成:

- engine: Valkey
- instance class: `cache.t4g.small` 相当を第一候補
- node count: `1`
- Multi-AZ: 初期は off
- encryption in transit / at rest: enabled
- subnet: private subnets
- security group: Go ECS / load-test Go ECS / match-worker から 6379 のみ許可

本番で cache 障害時の一時性能低下を許容できない場合は、後続で replica / Multi-AZ を追加する。

## 6. Redis/Valkey の責務

Redis/Valkey は次の値を cache する。

### 6.1 user matchmaking snapshot

`SubscribeMyMatchmakingStatus` が返す現在状態。

含める値:

- `match_making_status`
- `buddy_status`
- `buddy_id`
- `buddy_user_id`
- `updated_at`

### 6.2 StartMatchmakingV2 watch snapshot

`StartMatchmakingV2` stream が party 成立を検知するための値。

含める値:

- `match_making_status`
- `party_id`
- `party_created_at`
- `updated_at`

`StartMatchmakingV2` は `requested_at` 以降に作成された party のみを成立扱いにするため、cache に party_created_at を持たせ、handler / usecase 側で `party_created_at >= requested_at` を確認する。

## 7. Aurora との整合性方針

Aurora が正であり、Redis/Valkey は cache である。

基本順序:

1. Aurora transaction を commit する。
2. commit 後に Redis/Valkey を更新する。
3. Redis/Valkey 更新失敗は warn log / metric に出し、API 自体は成功扱いにする。

この順序により、cache に書けたが DB には書けていない状態を避ける。

cache が古い可能性は TTL と fallback で抑える。

- `match_making_status = waiting`: TTL `45s`
- `party_id` あり: TTL `15m`
- `buddy_failed`: TTL `15m`
- `none`: TTL `45s`

`StartMatchmakingV2` の watch では、cache に `party_id` がない場合は periodic に Aurora fallback する。初期実装では cache miss 時のみ Aurora を読む。必要なら後続で「N 回に 1 回 DB 確認」を追加する。

## 8. cache key 設計

key は環境を含め、dev / prod / loadtest が混ざらないようにする。

```text
meshica:{env}:matchmaking:user:{user_id}:status
meshica:{env}:matchmaking:user:{user_id}:watch
```

値は JSON とする。

`status` value:

```json
{
  "match_making_status": "waiting",
  "buddy_status": "success",
  "buddy_id": "uuid-or-empty",
  "buddy_user_id": "uuid-or-empty",
  "updated_at": "2026-05-05T12:00:00Z"
}
```

`watch` value:

```json
{
  "match_making_status": "none",
  "party_id": "uuid-or-empty",
  "party_created_at": "2026-05-05T12:00:05Z",
  "updated_at": "2026-05-05T12:00:05Z"
}
```

## 9. 書き込み・更新フロー

### 9.1 StartMatchmakingV2

`StartWaitingWithBuddyByUserID` の DB commit 後に、対象 user と buddy user の cache を `waiting` に更新する。

既存 repository は buddy user list を返していないため、実装では次のどちらかにする。

- repository method を追加し、更新対象 user ids を返す。
- cache 更新用に buddy membership を再取得する。

推奨は前者。DB 更新と同じ transaction で対象 user ids を確定し、commit 後に cache 更新する。

### 9.2 CancelMatchmaking

`CancelMatchmaking` / stream close により status が `none` に戻ったら、対象 user の cache を `none` に更新する。

### 9.3 worker party creation

`ApplyMatchResult` が party / party_memberships を作成し、matched user の status を `none` に戻した後、matched users の cache を更新する。

更新内容:

- `status`: `match_making_status = none`
- `watch`: `party_id`, `party_created_at`, `match_making_status = none`

この時点で matched user の buddy 関係も DB から削除する。cache 更新時の `status` snapshot は buddy なしの状態を反映し、成立後に古い buddy 表示を残さない。

この更新が `StartMatchmakingV2` stream の即時検知に効く。

### 9.4 buddy failure

`buddy_status_failures` に failed status が作られたら、対象 user の `status` cache を `buddy_status = failed` に更新する。

初期実装で write path をすべて拾えない場合は、`buddy_failed` を含む snapshot は DB fallback を優先する。buddy failure は頻度が低いため、最初の最適化対象は matchmaking status / party id とする。

## 10. 読み取りフロー

### 10.1 SubscribeMyMatchmakingStatus

1. `CachedMyMatchmakingStatusSnapshotRepository.GetMyMatchmakingStatusSnapshot` を呼ぶ。
2. Redis/Valkey に `status` key があれば返す。
3. miss / error / decode failure の場合は Postgres repository に fallback する。
4. fallback 結果を Redis/Valkey に write-through する。
5. handler は従来通り 5 秒ごとに stream response を送る。

status を 5 秒に 1 回送る前提は変えない。

### 10.2 StartMatchmakingV2 watch

1. `CachedStartMatchmakingV2WatchQueryRepository.GetStartMatchmakingV2WatchSnapshot` を呼ぶ。
2. Redis/Valkey に `watch` key があり、`party_created_at >= requested_at` なら party id を返す。
3. Redis/Valkey に `match_making_status != waiting` があれば canceled と同じ扱いにできる snapshot を返す。
4. miss / stale / error / decode failure の場合は Postgres repository に fallback する。
5. fallback 結果を Redis/Valkey に write-through する。

`StartMatchmakingV2` の watch interval は短くできるが、DB read は cache miss 時に限定する。

## 11. Terraform 実装方針

### 11.0 local development

local は AWS ElastiCache に接続しない。Redis protocol compatible な Valkey container を使う。

```yaml
valkey:
  image: valkey/valkey:8-alpine
  ports:
    - "6379:6379"
```

local env:

```text
MATCHMAKING_CACHE_PROVIDER=redis
MATCHMAKING_CACHE_ADDR=localhost:6379
MATCHMAKING_CACHE_TLS=false
MATCHMAKING_CACHE_TTL_STATUS=45s
MATCHMAKING_CACHE_TTL_PARTY=15m
```

cache を使わない local 開発も許可する。その場合は `MATCHMAKING_CACHE_PROVIDER` を未設定または `none` にし、現行の Postgres only 挙動を維持する。

local と AWS dev の差分は endpoint / TLS / network / metrics に閉じ込める。Redis protocol と cache key / TTL / fallback 挙動は同じにする。

### 11.1 module

`infra/modules/elasticache/valkey` を追加する。

module inputs:

- `service_name`
- `env`
- `vpc_id`
- `private_subnet_ids`
- `allowed_security_group_ids`
- `node_type`
- `engine_version`
- `port`
- `automatic_failover_enabled`
- `num_cache_clusters`

module outputs:

- `endpoint`
- `port`
- `security_group_id`
- `replication_group_id`

### 11.2 env/dev

`infra/env/dev` に次を追加する。

- Valkey replication group
- Valkey security group
- Go ECS security group から 6379 ingress
- load-test Go ECS security group から 6379 ingress
- match-worker ECS security group から 6379 ingress
- Go / load-test Go / match-worker task env:
  - `MATCHMAKING_CACHE_PROVIDER=redis`
  - `MATCHMAKING_CACHE_ADDR=<valkey-endpoint>:6379`
  - `MATCHMAKING_CACHE_TLS=true`
  - `MATCHMAKING_CACHE_TTL_STATUS=45s`
  - `MATCHMAKING_CACHE_TTL_PARTY=15m`

### 11.3 env/prod

prod は同じ module を使う。

初期は dev と同じ single node も可能だが、本番の cache 可用性を上げるなら `num_cache_clusters = 2` と automatic failover を検討する。月 5,000 円目標を優先する場合は single node から開始し、cache 障害時は Aurora fallback でサービス継続する。

## 12. Go 実装方針

### 12.1 package

Redis/Valkey client と matchmaking-specific cached repository は `backend/src/infrastructure/matchmaking` に置く。

初期実装では package 分割を増やしすぎず、`cache_config.go` と `cache_repository.go` にまとめる。
将来、chat や user profile など matchmaking 以外でも cache を使う場合は、Redis client lifecycle を `backend/src/infrastructure/cache` に切り出す。

### 12.2 interfaces

domain repository interface は既存を活かす。

- `MyMatchmakingStatusSnapshotRepository`
- `StartMatchmakingV2WatchQueryRepository`

これらを実装する decorator を追加する。

```go
type CachedMatchmakingSnapshotRepository struct {
    cache CacheClient
    origin *PostgresMatchmakingRepository
}
```

usecase は cache の存在を知らない。DDD 的には cache は infrastructure concern とし、usecase / domain model には Redis を露出しない。

### 12.3 route wiring

`route.go` で env を見て repository を差し替える。

```text
MATCHMAKING_CACHE_PROVIDER=redis:
  cacheClient = Redis/Valkey client
  statusSnapshotRepository = Cached...
  watchQueryRepository = Cached...
default:
  postgresRepository
```

local は `MATCHMAKING_CACHE_ADDR=localhost:6379` / `MATCHMAKING_CACHE_TLS=false`、AWS dev / prod は ElastiCache endpoint / `MATCHMAKING_CACHE_TLS=true` を使う。

通常の write repository は Postgres を使い続ける。

### 12.4 write-through

初期実装では、cache 更新の責務を usecase の外側に散らしすぎないようにする。

候補:

- Postgres repository を decorator で包み、write method 成功後に cache 更新する。
- usecase に cache updater を追加する。

推奨は repository decorator。

理由:

- usecase に Redis を意識させない。
- DB write 成功後の cache update を repository 層でまとめられる。
- cache update failure を warn に落として business flow を止めない設計にしやすい。

ただし、`ApplyMatchResult` は match-worker repository 側にあるため、worker 用 decorator も必要になる。

## 13. failure mode

| 条件 | 期待挙動 |
| --- | --- |
| Redis/Valkey 接続失敗 | Aurora fallback。warn log と metric を出す |
| cache miss | Aurora fallback し、結果を cache に保存する |
| JSON decode failure | key を削除または上書きし、Aurora fallback |
| cache update 失敗 | API / worker は成功扱い。warn log と metric |
| Redis/Valkey node restart | 一時的に Aurora read が増えるが、機能は継続する |
| cache に古い party_id がある | `party_created_at >= requested_at` で古い party を除外する |
| cache に古い waiting がある | TTL で消える。cancel / matched write path で `none` に更新する |

## 14. observability

最低限、log または metric で次を確認できるようにする。

- cache hit count
- cache miss count
- cache fallback to DB count
- cache read error count
- cache write error count
- cache decode error count
- Redis/Valkey connection count
- Redis/Valkey CPU / memory / evictions
- Aurora CPU / DatabaseConnections / CommitThroughput
- `StartMatchmakingV2` p50 / p90 / p95 / p99

load test では Redis 導入前後で次を比較する。

- Aurora CPU peak
- Aurora read query rate
- `StartMatchmakingV2` latency
- `SubscribeMyMatchmakingStatus` stream error
- Redis CPU / memory

## 15. テスト観点

- cache hit 時、`SubscribeMyMatchmakingStatus` が DB を読まずに response を組み立てる。
- cache miss 時、DB fallback して response を返し、cache に保存する。
- Redis error 時、DB fallback して API は成功する。
- `StartMatchmakingV2` watch が cache の party_id を検知して response を返す。
- `party_created_at < requested_at` の party_id は無視する。
- matched 後に status cache が `none` へ更新される。
- canceled 後に status cache が `none` へ更新される。
- cache update failure で DB transaction の成功を巻き戻さない。
- `MATCHMAKING_CACHE_PROVIDER` 未設定時は現行 Postgres only の挙動を維持する。

## 16. 今回やらないこと

- Redis/Valkey を正の datastore にすること。
- party / message / user profile 全体の cache 化。
- Redis pub/sub による即時通知化。
- mobile の API contract 変更。
- `SubscribeMyMatchmakingStatus` の 5 秒送信間隔変更。
- worker algorithm の変更。
- production の Multi-AZ 構成確定。
