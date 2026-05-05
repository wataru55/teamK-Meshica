# 2026-05-05 Matchmaking Status Cache Exec Plan

- Status: Active
- 作成日: 2026-05-05
- Design doc: `../../../backend/docs/design-doc/matchmaking-status-cache.md`
- 関連 issue: none
- Owner: TBD

## 目的

ElastiCache for Valkey を Redis compatible cache として導入し、`SubscribeMyMatchmakingStatus` と `StartMatchmakingV2` watch の Aurora SQL read を減らす。

Aurora は正の永続 store のままにし、Redis/Valkey は月額 5,000 円程度の read cache として使う。

## 対象範囲

- Terraform
  - Valkey / Redis compatible cache の追加
  - security group
  - private subnet 配置
  - Go ECS / load-test Go ECS / match-worker ECS への env 追加
  - outputs
- Go backend
  - Redis client lifecycle
  - local Valkey container 対応
  - matchmaking status snapshot cache
  - StartMatchmakingV2 watch snapshot cache
  - write-through / cache invalidation
  - fallback to Aurora
- 負荷試験
  - Redis 導入前後の 500 users combined 比較

## スコープ外

- Redis/Valkey を正の datastore にすること。
- mobile API contract の変更。
- `SubscribeMyMatchmakingStatus` の 5 秒送信間隔変更。
- Redis pub/sub による即時通知化。
- production Multi-AZ 構成の最終決定。
- chat / message API の cache 化。

## 前提

- Aurora が正である。
- Redis/Valkey は cache miss / 障害時に失われてもよい。
- cache 障害時は Aurora fallback で機能継続する。
- 初期構成は月額 5,000 円程度を目標にする。
- local は AWS ElastiCache に接続せず、Valkey container を使う。
- dev で先に検証し、prod は同じ Terraform module を使う。
- 500 users combined 負荷試験の baseline は `docs/load-testing-results/2026-05-05-dev-combined-matchmaking.md` に記録済み。

## issue 対応範囲

親 issue は未紐付け。

今回の対応範囲は設計 doc 作成と、後続実装の作業単位定義である。

## 実施ステップ

1. Terraform module を追加する。
   - `infra/modules/elasticache/valkey`
   - replication group
   - subnet group
   - security group
   - outputs
2. local 用 Valkey container を追加する。
   - `valkey/valkey:8-alpine`
   - local env: `MATCHMAKING_CACHE_ADDR=localhost:6379`
   - local env: `MATCHMAKING_CACHE_TLS=false`
   - cache 無効時は env 未設定で Postgres only
3. dev に Valkey を追加する。
   - private subnets
   - `cache.t4g.small` 相当
   - single node
   - Go ECS / load-test Go ECS / match-worker から 6379 を許可
4. prod に同じ module を追加する。
   - 初期は single node
   - Multi-AZ 化は未確定事項として残す
5. ECS task env を追加する。
   - `MATCHMAKING_CACHE_PROVIDER`
   - `MATCHMAKING_CACHE_ADDR`
   - `MATCHMAKING_CACHE_TLS`
   - `MATCHMAKING_CACHE_TTL_STATUS`
   - `MATCHMAKING_CACHE_TTL_PARTY`
6. Go に Redis client package を追加する。
   - connection timeout
   - read/write timeout
   - TLS 切り替え
   - health check
   - graceful close
7. `MyMatchmakingStatusSnapshotRepository` の cached decorator を追加する。
   - hit
   - miss fallback
   - error fallback
   - write-through
8. `StartMatchmakingV2WatchQueryRepository` の cached decorator を追加する。
   - party_created_at による requested_at check
   - miss fallback
   - error fallback
9. write-through を追加する。
   - Start waiting
   - Cancel
   - worker ApplyMatchResult
   - buddy failure は初期実装で可能なら対応、難しければ DB fallback 優先
10. route wiring を追加する。
   - env 未設定なら Postgres only
   - env `redis` なら cached repository を使う
11. unit test を追加する。
12. local Valkey container で smoke test を実行する。
13. dev に apply / deploy する。
14. dev smoke test を実行する。
15. 500 users combined を再実行する。
16. 結果 doc に Redis 導入後の結果を記録する。

## 検証観点

- Terraform
  - `terraform fmt`
  - `terraform validate`
  - plan に既存 Aurora / Cognito / ALB の不要変更が出ない
  - Valkey の追加リソースだけが作られる
- Go
  - `go test ./src/...`
  - local Valkey container で cache 有効時の smoke test が通る
  - Redis なし env で既存挙動が変わらない
  - Redis error 時に API が失敗しない
  - cache hit 時に DB fallback しない
  - cache miss 時に DB fallback する
- 負荷試験
  - `StartMatchmakingV2` success `500 / 500`
  - `SubscribeMyMatchmakingStatus` success `500 / 500`
  - Aurora CPU peak が Redis 導入前より下がる
  - Redis CPU / memory に余裕がある
  - p90 が悪化しない

## 未確定事項

- dev / prod の node type を `cache.t4g.micro` にするか `cache.t4g.small` にするか。
- prod を single node で開始するか、Multi-AZ にするか。
- Redis auth token を使うか、security group + TLS のみで始めるか。
- cache metrics を CloudWatch custom metrics に出すか、log 集計で始めるか。
- buddy failure cache 更新を初期実装に含めるか。
- write-through の実装単位を repository decorator に寄せ切れるか。

## 進捗メモ

- 2026-05-05: design doc と exec plan を作成。
- 2026-05-05: Terraform に ElastiCache for Valkey module を追加。dev / prod に single node `cache.t4g.small`、private subnet 配置、Go ECS / match-worker からの 6379 ingress、ECS cache env、outputs を追加。
- 2026-05-05: Go に Redis/Valkey client と matchmaking repository decorator を追加。API / match-worker で env が `MATCHMAKING_CACHE_PROVIDER=redis` の場合に cache を使う。local docker compose に Valkey container を追加。
- 2026-05-05: dev に Valkey を apply / deploy し、Flutter 実機でマッチング成立を確認。
- 2026-05-05: Valkey 有効の 500 users combined 負荷試験を実施。`StartMatchmakingV2` は `500 / 500` 成功、error `0`、p90 `5.03s`。Aurora CPU peak は `33% - 40%`、DatabaseConnections は約 `10` まで低下。結果は `docs/load-testing-results/2026-05-05-dev-combined-matchmaking.md` に記録。
