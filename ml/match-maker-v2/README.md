# match-maker v2

距離 (緯度経度) と拠点 (region) を考慮した Proximity Greedy マッチメイキング gRPC サービス。

## 設計の正本

- 設計 (proximity greedy): `[../../docs/design-docs/match-maker-v2-proximity-greedy.md](../../docs/design-docs/match-maker-v2-proximity-greedy.md)`
- 設計 (encounter aware): `[../../docs/design-docs/match-maker-v2-encounter-aware.md](../../docs/design-docs/match-maker-v2-encounter-aware.md)`
- 実装計画 (proximity greedy): `[../../docs/exec-plans/active/2026-04-28-match-maker-v2.md](../../docs/exec-plans/active/2026-04-28-match-maker-v2.md)`
- 実装計画 (encounter aware): `[../../docs/exec-plans/active/2026-04-29-match-maker-v2-encounter-aware.md](../../docs/exec-plans/active/2026-04-29-match-maker-v2-encounter-aware.md)`
- 領域ガイド (本領域 AI 入口): `[AGENTS.md](AGENTS.md)`

## v1 (`../match-maker/`) との違い

| | v1 | v2 |
|---|---|---|
| アルゴリズム | random / tag-greedy | Proximity Greedy (距離) |
| 拠点 (region) | 未対応 | 拠点中心 + 半径円で割当、異 region は不可 |
| DB アクセス | psycopg raw SQL | SQLAlchemy 2.0 + GeoAlchemy2 |
| サブドメイン分割 | layer-first | hybrid (`domain/{matching,region}/...`) |
| 状態 | 並走 | 並走 (本 PR では追加のみ) |

## クイックスタート

```bash
make setup             # uv sync --frozen
make lint              # ruff check
make test              # pytest 全部 (unit + e2e + golden)
make serve             # gRPC server (要 .env)
```

## 設定: 入力チャネルの切り分け

**secret は env、operational config は CLI 引数** で渡す方針です。env は `python-dotenv` が起動時に `.env` を `os.environ` にロードします（本番コンテナでは orchestrator 側の env が優先、`.env` がなくても no-op）。

### env (`.env` 経由・必須)

DB 接続情報は **5 分割** で持ちます。secret manager (AWS Secrets Manager / K8s Secret 等) から `DB_PASSWORD` だけ別注入する運用が容易です。SQLAlchemy URI は `_build_database_url()` で `quote_plus` して合成します。

| 変数 | 用途 |
|---|---|
| `DB_USER` | DB ユーザー名 |
| `DB_PASSWORD` | DB パスワード（secret 本体）|
| `DB_HOST` | DB ホスト |
| `DB_PORT` | DB ポート (例: `5432`) |
| `DB_NAME` | DB 名 |

CLI 引数にしない理由：パスワード平文が `ps` / `docker inspect` / shell history から見えるため。

### CLI 引数 (`make` 変数 or `python -m ... --flag` で上書き可)

| Make 変数 | CLI フラグ | デフォルト | 用途 |
|---|---|---|---|
| `HOST` | `--host` | `[::]` | listen host |
| `PORT` | `--port` | `50051` | gRPC listen port |
| `MAX_WORKERS` | `--max-workers` | `10` | thread pool 数 |
| `REGION_RADIUS_METERS` | `--region-radius-meters` | `15000` | region 半径 (m) |
| `ENCOUNTER_ALPHA` | `--encounter-alpha` | `3.0` | 過去同席ペナルティ強度。`0` で encounter 機能 OFF (純 haversine) |
| `ENCOUNTER_DECAY_DAYS` | `--encounter-decay-days` | `90` | exp 減衰の時定数 (日)。値が大きいほど昔の出会いも尾を引く |
| `ENCOUNTER_WINDOW_DAYS` | `--encounter-window-days` | `365` | これ以上昔の出会いは完全無視 (日) |
| `DB_POOL_PRE_PING` | `--db-pool-pre-ping` / `--no-db-pool-pre-ping` | `true` | DB pool checkout 時に `SELECT 1` で health check を入れるか |
| `DB_POOL_SIZE` | `--db-pool-size` | `5` | SQLAlchemy connection pool 常駐数 |
| `DB_MAX_OVERFLOW` | `--db-max-overflow` | `10` | pool 上限を超えて作る一時 connection 数 |
| `LOG_LEVEL` | `--log-level` | `INFO` | `DEBUG` / `INFO` / `WARNING` / `ERROR` / `CRITICAL` |

例:

```bash
make serve PORT=50052 LOG_LEVEL=DEBUG ENCOUNTER_ALPHA=0.0
```
