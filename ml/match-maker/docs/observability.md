# match-maker observability (Sentry)

match-maker の本番 observability を Sentry に集約する。本ドキュメントが運用上の正本であり、Sentry UI 側の設定はここに書かれた内容と一致させる。

関連:

- 実装計画: `../../docs/exec-plans/active/2026-04-27-match-maker-observability-prod.md`
- コード本体: `ml/match-maker/src/sentry_observer.py`
- smoke スクリプト: `ml/match-maker/src/scripts/sentry_smoke.py`

## 全体像

```
[match-maker process]
   │   sentry-sdk (Python) + GRPCIntegration
   │   ・before_send で gRPC CANCELLED / DEADLINE_EXCEEDED を drop
   │   ・set_tag("service", "match-maker")
   │   ・send_default_pii=False
   ▼
[Sentry Project: match-maker]
   │   environment / release / level / suspect commits
   ▼
[Slack workspace: 26新卒テク研修]
   │   ・Personal Notifications (DM)
   │   ・Alert Rule 通知 (channel)
   ▼
[#26-tech-team-k]   (検証 channel)
[#alerts-matchmaker-prod ※仮称]   (本番 channel、決定後に作成)
```

## environment 値の定義

`SENTRY_ENVIRONMENT` 環境変数の値はチームで以下に固定する。Sentry にとっては任意文字列だが、Alert Rule の filter 条件と一致させるため運用ルールとして決める。

| 値 | 想定実行環境 | 通知 | サンプリング |
|---|---|---|---|
| `development` | 開発者の手元 (`make serve`、ユニットテスト) | 流さない | `traces=0.0` |
| `staging` | 検証用デプロイ + smoke test | `#26-tech-team-k` (検証 channel) | `traces=0.0` (必要時のみ 0.05) |
| `production` | ECS Fargate 本番 | `#alerts-matchmaker-prod` (仮称) | `traces=0.0` (G5 NO の方針に従い performance は別ツール) |

`development` 既定は `_DEFAULT_SENTRY_ENVIRONMENT` 定数で担保。`.env` に書く値もこのいずれかから選ぶ。

## release 命名規則

**`match-maker@<git short sha>`** を採用する。

| 規則 | 例 |
|---|---|
| 形式 | `<service>@<git short sha 7 桁>` |
| 値の例 | `match-maker@abc1234` |
| 出どころ | GitHub Actions の `git rev-parse --short HEAD` |

mono-repo で複数サービスが同じ Sentry org / Slack workspace を共有する前提で命名している。`backend@<sha>`、`mobile@<sha>` のように横展開できる。

`SENTRY_RELEASE` の伝搬経路 (`ecr.yaml` workflow 経由):

```
GitHub Actions: ecr.yaml (workflow_dispatch)
   │   short_sha = git rev-parse --short HEAD
   │   release  = match-maker@${short_sha}
   ▼
docker build --build-arg SENTRY_RELEASE=match-maker@<sha>
   │   deploy/python/Dockerfile の ARG → ENV で image に焼き込む
   ▼
ECR push → ECS task definition register → ECS update-service
   │   task def の environment[] で SENTRY_ENVIRONMENT を設定
   │   task def の secrets[] で SENTRY_DSN を Secrets Manager から注入
   ▼
ECS Fargate task 起動
   │   container env = SENTRY_DSN + SENTRY_ENVIRONMENT + SENTRY_RELEASE
   │   sentry_observer.configure_sentry() が True を返し SDK 有効化
   ▼
発生 event の `release` / `environment` フィールドに自動付与
   ▼
getsentry/action-release@v3 で release 登録 + commit 紐付け + finalize
   │   (ECS が安定した後に同 workflow 内で実行)
   ▼
Sentry UI: Releases / Suspect Commits / Regression / Release Health
```

## Alert Rule の構成

最終形は以下の 3 本に整理する。検証中に作った rule は `staging-debug` として残す。

| rule 名 | trigger (WHEN) | filter (IF) | action (THEN) | 状態 |
|---|---|---|---|---|
| `staging-debug` | any of: new issue / state resolved→unresolved / marked high priority | `environment = staging` | `#26-tech-team-k` に Slack 投稿 | 既存・現行 |
| `prod-error-new` | `A new issue is created` | `environment = production` AND `level >= error` | 本番 channel に Slack 投稿 | **未作成** (channel 確定後) |
| `prod-regression` | `An issue changes state from resolved to unresolved` | 同上 | 本番 channel に Slack 投稿 | **未作成** |

検証で得た学び:

- `Sentry marks a new issue as high priority` 単独 trigger は同 fingerprint の event で再発火しない。検証ループには `state resolved → unresolved` を組み合わせる
- channel 指定は **dropdown から選択** すること。channel ID をテキストで貼ると `##C0AQU552ECB` のような不正値になり silent fail する
- `Send Test Notification` ボタンは trigger / filter を bypass するので、本番 event の発火確認には使えない

## Ownership Rules の現状

検証段階では個人 email で振り分けている。

```text
tags.environment:staging  li_yanchun@cyberagent.co.jp
```

将来的に Sentry team を作成して `#ml-matchmaker` のような team slug へ移行する (G6 LATER、別計画で扱う)。現フェーズでは個人ベースを維持する。

path-based の owner ルールも入れたい場合は以下を参考に追加する (Tier 5 で実施):

```text
path:**/matching/domain/**           #ml-matchmaker
path:**/matching/application/**      #ml-matchmaker
path:**/matching/infrastructure/**   #ml-matchmaker
path:**/matching/interface/**        #ml-matchmaker
path:**/server.py                    #ml-matchmaker
path:**/sentry_observer.py           #ml-matchmaker
path:**/scripts/**                   #ml-matchmaker
path:**/generated/**                 #platform-proto
```

## Smoke test 手順

`make smoke-sentry` で 1 件の `RuntimeError` を Sentry へ送信する。

```bash
cd ml/match-maker

# 既定 (environment=staging で送信)
make smoke-sentry

# メッセージを変える
make smoke-sentry SMOKE_MESSAGE="reopen test $(date +%s)"

# 別 environment へ送る (production には絶対に使わない)
make smoke-sentry SMOKE_ENVIRONMENT=staging-yanchun
```

注意点:

- `SENTRY_DSN` は `.env` から読まれる。`.env` は `.gitignore` 済みなので commit しない
- 同じ stacktrace は同じ fingerprint で集約される。同 Issue を再発火させたい場合は **Sentry UI で Resolve してから** smoke を打つこと
- 検証済 event を本番 channel に流さないため、`SMOKE_ENVIRONMENT` の既定は `staging` で固定している (Makefile)

## Deploy + Release 登録手順

`match-maker` の deploy は **既存の `Build And Push Container Images` workflow (`.github/workflows/ecr.yaml`)** に統合されている。Sentry 専用の deploy workflow は無い。

### 1. workflow を実行する

`Actions → Build And Push Container Images → Run workflow` から:

| input | 設定 |
|---|---|
| `environment` | `dev` / `staging` / `production` のいずれか (Sentry の environment 値もこれに揃う) |
| `build_target` | deploy したい branch / tag (例 `develop`, `main`, `v1.2.0`) |
| `push_python` | `true` (match-maker を deploy する場合) |
| `push_go` | `true` / `false` (backend を同時に deploy するか) |

### 2. workflow が実行する内容 (python-image job)

1. `build_target` で checkout
2. `short_sha = git rev-parse --short HEAD`、`release = match-maker@${short_sha}` を計算
3. ECR login
4. `docker build --build-arg SENTRY_RELEASE=match-maker@<sha>` で image を build
   - `deploy/python/Dockerfile` 内の `ARG SENTRY_RELEASE` → `ENV SENTRY_RELEASE` で image に焼き込まれる
5. Dockle scan
6. ECR push (image-tag + latest)
7. `python-task-def.json` を `sed` で展開:
   - `IMAGE_TAG` → 実 ECR image URI
   - `ACCOUNT_ID` → AWS account
   - `SENTRY_ENVIRONMENT_VALUE` → `inputs.environment` (`dev`/`staging`/`production`)
8. `aws ecs register-task-definition` で新 revision を登録
9. `aws ecs update-service --force-new-deployment` で ECS service を更新
10. `aws ecs wait services-stable` で安定するまで待つ
11. **`getsentry/action-release@v3`** で Sentry に release 登録 + commit 紐付け + finalize + deploy 記録 (`continue-on-error: true` なので未設定 secrets でも deploy は green)

### 3. ECS task の runtime 環境変数

`python-task-def.json` で以下が container に注入される:

| name | 由来 | 値 |
|---|---|---|
| `SENTRY_DSN` | `secrets[]` → AWS Secrets Manager | `meshica-<env>-sentry-dsn` |
| `SENTRY_ENVIRONMENT` | `environment[]` (sed で置換) | `dev` / `staging` / `production` |
| `SENTRY_TRACES_SAMPLE_RATE` | `environment[]` | `0.0` (G5 NO の方針) |
| `SENTRY_PROFILES_SAMPLE_RATE` | `environment[]` | `0.0` |
| `SENTRY_RELEASE` | image の `ENV` (build-arg 経由) | `match-maker@<sha>` |

### 4. 必要な事前準備 (一回だけ)

#### AWS Secrets Manager に DSN を登録

各 environment で 1 件ずつ作成:

```bash
aws secretsmanager create-secret \
  --name meshica-dev-sentry-dsn \
  --secret-string 'https://<public_key>@<orgid>.ingest.sentry.io/<project_id>'

aws secretsmanager create-secret \
  --name meshica-staging-sentry-dsn \
  --secret-string '...'

aws secretsmanager create-secret \
  --name meshica-production-sentry-dsn \
  --secret-string '...'
```

ECS task の `executionRoleArn` (`meshica-<env>-task-exec-role`) に `secretsmanager:GetSecretValue` 権限を付与する必要がある。terraform / CDK で管理しているなら policy を追加。

#### GitHub repo secrets

| secret 名 | 値 | 取得元 |
|---|---|---|
| `SENTRY_AUTH_TOKEN` | Sentry org の Internal Integration Token (scope: `project:releases`, `org:read`) | Sentry: `Settings → Custom Integrations → Internal Integration` |
| `SENTRY_ORG` | org slug | Sentry URL (`sentry.io/organizations/<slug>/`) |
| `SENTRY_PROJECT` | project slug (`match-maker`) | Sentry URL (`sentry.io/.../projects/<slug>/`) |

これらが未設定でも `Register Sentry release` step は `continue-on-error: true` のため deploy 自体は成功する (release 登録だけ skip 相当)。

### 5. 手元で release 名を確認したい時

```bash
git rev-parse --short HEAD
# 例: abc1234
# release name: match-maker@abc1234
```

Sentry UI の `Releases` から同じ文字列が見えるはず。

## PII / Compliance

- SDK 側: `send_default_pii=False` を `sentry_observer.configure_sentry` で固定
- Sentry 側: `Project Settings → Security & Privacy → Data Scrubbing` で IP / email / Authorization header 等の既定 mask が ON であることを確認する
- 高 cardinality データ (`user_id`, `request_id`, timestamp) は tag に入れない。必要なら `set_context` を使う
- backend と連携して個人識別情報を context に入れる場合は、必ずマスク方針を本ドキュメントに追記してから実装する

## Troubleshooting

### Slack DM は来るが channel に出ない

- Personal Notification と Alert Rule は別経路。channel 投稿は Alert Rule の Action 経由
- 確認順:
  1. `Send Test Notification` で channel に届くか (channel 配線確認)
  2. Alert Rule の WHEN / IF が満たされているか (Issue 詳細の Activity を確認)
  3. private channel の場合 `/invite @Sentry` を実行したか

### `make smoke-sentry` で event が増えても Slack に出ない

- 既存 fingerprint の Issue にマージされている可能性。Sentry UI で当該 Issue を Resolve してから再実行
- Alert Rule の trigger に `An issue changes state from resolved to unresolved` を含めると検証ループが楽になる

### `service` tag が event に付かない

- `configure_sentry()` の戻り値が `False` (= DSN 未設定) の場合は SDK 自体が初期化されないため、tag も付かない
- `sentry_disabled reason=missing_dsn` のログが出ていないか確認

### Suspect Commits が Slack 通知に出ない

- Sentry Project の `Settings → Integrations → Repositories` に repo が登録されているか
- Sentry org に GitHub integration が connect されているか (`Settings → Integrations → GitHub`)
- workflow が `set_commits: auto` を含む `getsentry/action-release` を実行できているか

## ロールバック

| 操作 | 方法 |
|---|---|
| Alert Rule を巻き戻す | Sentry UI の各 rule で change history から復元 |
| Release 登録を取り消す | `sentry-cli releases delete <release>` |
| workflow を止める | `workflow_dispatch` トリガーを追加実行しない (進行中の job は cancel 可) |
| コードを巻き戻す | Phase 1 の commit を revert (134 件のテストで戻りを担保) |
