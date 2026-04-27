# 実行計画: match-maker 本番 observability (Sentry) 整備

## 目的

ローカル smoke で配線確認した Sentry を、match-maker の **本番運用に耐える状態** まで引き上げる。具体的には Suspect Commits・Regression 検知・Release Health による品質可観測性を解禁し、本番 alert を Slack の正しい channel へルーティングする。

ゴールはチームヒアリングで以下に絞られている。


| ID  | ゴール                                                        | 判定                                               |
| --- | ---------------------------------------------------------- | ------------------------------------------------ |
| G1  | 本番 error の即時 Slack 通知                                      | MUST                                             |
| G2  | Suspect Commits (誰の commit が原因か)                           | MUST                                             |
| G3  | Regression 検知 (resolve 済 bug の再発)                          | MUST                                             |
| G4  | Release Health (deploy 直後の error rate 監視)                  | MUST                                             |
| G5  | Performance / Tracing                                      | **NO**                                           |
| G6  | Ownership / Assignment 自動化                                 | LATER (Tier 5、スコープ外)                             |
| G7  | Cost / quota の予測                                           | NO (ただし Spike Protection は無料防御として ON)            |
| G8  | PII を Sentry に送らない                                         | MUST (`send_default_pii=False` 既存 + scrubber 確認) |
| G9  | scope は match-maker 単体 → 検証後に backend / mobile / 他 ml に横展開 | match-maker 単体で固める                               |
| G10 | deploy cadence は手動                                         | GitHub Actions の `workflow_dispatch` で半手動        |


## 対象範囲

- `ml/match-maker/src/sentry_observer.py` の本番化 (Phase 1 で完了済み: `service` tag、`before_send` での gRPC noise drop、起動時 `capture_message` 削除)
- `ml/match-maker/docs/observability.md` の新規作成 / 更新 (運用手順の正本)
- `deploy/python/Dockerfile` への `SENTRY_RELEASE` build arg 追加
- **既存 `.github/workflows/ecr.yaml` (Build And Push Container Images) への Sentry 統合** ※ 当初予定していた新規 workflow `match-maker-deploy.yaml` は redundant のため作成・即時削除
  - `python-image` job に `SENTRY_RELEASE` build-arg を追加
  - `python-task-def.json` の sed 置換に `SENTRY_ENVIRONMENT_VALUE` を追加
  - `getsentry/action-release@v3` で release 登録 + commit 紐付け + finalize step を追加
- `.github/task-definitions/python-task-def.json` への `environment` / `secrets` フィールド追加
  - `SENTRY_ENVIRONMENT` / `SENTRY_TRACES_SAMPLE_RATE` / `SENTRY_PROFILES_SAMPLE_RATE` を平文で
  - `SENTRY_DSN` を AWS Secrets Manager 経由で
- AWS Secrets Manager の DSN secret 作成手順を docs に明記 (実作業は人手・別タスク)
- Sentry 側 UI 設定 (GitHub integration、Alert Rule 本番化、Spike Protection、Data Scrubbing 確認)
- Release 命名規則: **`match-maker@<git short sha>`** (mono-repo を見越した命名)

## スコープ外

- 他サービス (`backend`, `mobile`, `ml/destination-recommender`) の Sentry 統合 (G9 後半・別計画で実施)
- Sentry org への全メンバー招待・Sentry Team の作成・Ownership Rules の team slug 化 (G6 LATER)
- Performance / Tracing 系 (`traces_sample_rate` は `0.0` のまま、`profiles_sample_rate` も同様)
- Slack 通知のカスタム formatter / webhook (デフォルトで十分)
- Sentry Sessions 集計の細かい session 境界調整
- ECS task 実行ロール (`meshica-<env>-task-exec-role`) への `secretsmanager:GetSecretValue` 権限付与の terraform / IaC 変更 (権限変更自体は本計画で必要だが、IaC 反映は別 PR)

## 前提

- ローカル開発で `make smoke-sentry` が成功し、Slack channel `#26-tech-team-k` への配線が完了していること (確認済み)
- `ml/match-maker/src/sentry_observer.py` Phase 1 改修が main にマージされていること (`service` tag、`before_send`、起動 `capture_message` 撤去)
- Sentry org が `26新卒テク研修` Slack workspace と connect 済みであること (確認済み)
- Sentry Project `match-maker` が存在し、DSN が `.env` 経由で利用可能であること (確認済み)
- ECR repo / ECS cluster / ECS service / IAM role 等の deploy infra は **既存の `ecr.yaml` workflow が既に動作している前提**。本計画ではその flow に Sentry 関連 step を統合する
- AGENTS.md の方針に基づき、AI が deploy 設計を独断で決めない。本計画は対象範囲を Sentry 周辺に限定する
- **当初は `match-maker-deploy.yaml` を新規作成する想定だったが、既存 `ecr.yaml` と完全に重複する役割 (build → ECR push → ECS update) を持つため、新 workflow は作らず既存に統合する方針へ変更**。AGENTS.md の「不整合があれば黙って補完せず報告する」に従い、ここに記録

## 実施ステップ

### Tier A: コード・設定 (本計画で実装)

1. `ml/match-maker/docs/observability.md` を新規作成 / 更新し、以下を 1 枚にまとめる
   - Sentry environment 値の意味 (`development` / `staging` / `production`)
   - Alert Rule の構成 (本計画後の最終形)
   - Ownership Rules の現状 (個人 email、Tier 5 で team slug 化予定)
   - Smoke test 手順 (`make smoke-sentry`)
   - Release 命名規則 (`match-maker@<sha>`)
   - **Deploy + Release 登録手順 (`ecr.yaml` 経由) と必要な GitHub repo secrets / AWS Secrets Manager 準備手順**
   - PII 方針 (`send_default_pii=False` + Sentry 側 Data Scrubbing)
2. `deploy/python/Dockerfile` 末尾に `ARG SENTRY_RELEASE=unknown` と `ENV SENTRY_RELEASE=${SENTRY_RELEASE}` を追加し、build 時に値を埋め込めるようにする
3. `.github/task-definitions/python-task-def.json` を更新
   - `environment[]` に `SENTRY_ENVIRONMENT` (`SENTRY_ENVIRONMENT_VALUE` placeholder)、`SENTRY_TRACES_SAMPLE_RATE=0.0`、`SENTRY_PROFILES_SAMPLE_RATE=0.0` を追加
   - `secrets[]` に `SENTRY_DSN` (`arn:...:secret:meshica-SENTRY_ENVIRONMENT_VALUE-sentry-dsn`) を追加
4. `.github/workflows/ecr.yaml` の `python-image` job に Sentry 関連 step を統合
   - `Get image tag` step に `short-sha` output を追加
   - 新規 step `Compute Sentry release name` で `match-maker@<short-sha>` を計算
   - `Build image` step に `build-args: SENTRY_RELEASE=...` を追加
   - `Prepare task definition` step の sed に `SENTRY_ENVIRONMENT_VALUE` 置換を追加
   - `Wait for service stability` の後に `getsentry/action-release@v3` step (`continue-on-error: true`) を追加
   - secrets: `SENTRY_AUTH_TOKEN` / `SENTRY_ORG` / `SENTRY_PROJECT` を repo secrets で参照
5. `match-maker-deploy.yaml` を作成していた場合は削除 (本計画の経過で確認した重複)

### Tier A.5: AWS / GitHub 側の事前準備 (人作業)

1. AWS Secrets Manager に Sentry DSN を登録 (環境ごと)
   - `meshica-dev-sentry-dsn` / `meshica-staging-sentry-dsn` / `meshica-production-sentry-dsn`
   - 値は Sentry Project `match-maker` の Client Keys (DSN)
2. ECS task 実行ロール `meshica-<env>-task-exec-role` に `secretsmanager:GetSecretValue` permission を付与 (上記 secret ARN に対して)
3. GitHub repo secrets に以下を登録
   - `SENTRY_AUTH_TOKEN` (Sentry Internal Integration Token、scope: `project:releases`, `org:read`)
   - `SENTRY_ORG` (org slug)
   - `SENTRY_PROJECT` (`match-maker`)

### Tier B: Sentry UI 設定 (人作業・docs に手順記載)

1. Sentry org `Settings → Integrations → GitHub` で repo `fresh26-team-k` を connect
2. Sentry Project `match-maker` の `Settings → Integrations → Repositories` に同 repo を追加 (Suspect Commits の前提)
3. Alert Rule を 3 本に整理
  - `prod-error-new`: WHEN `A new issue is created`, IF `environment=production AND level>=error`, THEN `#alerts-matchmaker-prod` (channel 名は別決定)
  - `prod-regression`: WHEN `An issue changes state from resolved to unresolved`, IF 同上, THEN 同 channel
  - `staging-debug`: WHEN any, IF `environment=staging`, THEN `#26-tech-team-k` (現行 channel を流用)
4. `Settings → Subscription → Spike Protection` を ON
5. `Project Settings → Security & Privacy → Data Scrubbing` で IP / email / その他 PII の mask 既定値を確認、必要に応じて追加 rule
6. `Project Settings → Issue Grouping → Auto Resolve after inactivity` を 30 日に設定

### Tier C: 検証

1. `Actions → Build And Push Container Images → Run workflow` で `environment=dev`、`push_python=true`、`push_go=false` を選んで実行
   - 完了後 ECS task の env が `SENTRY_DSN` / `SENTRY_ENVIRONMENT=dev` / `SENTRY_RELEASE=match-maker@<sha>` を持つことを `aws ecs describe-tasks` で確認
   - CloudWatch Logs (`/ecs/meshica-dev/python`) で `sentry_disabled reason=missing_dsn` が **出ていない** ことを確認 (= SDK が有効化された)
   - Sentry UI `Releases` 画面に `match-maker@<sha>` が登録され、commit list が GitHub から取得できることを確認
2. ECS task 上で意図的に gRPC 経由のエラーを発生させ (例: 不正な request)、Sentry に event が届くことと `release` / `environment` フィールドが正しいことを確認
3. `make smoke-sentry SMOKE_ENVIRONMENT=staging SMOKE_MESSAGE="release verify $(date +%s)"` を実行し、event に release が付与されることを Sentry Issue 詳細で確認 (ローカル経路の継続検証)
4. Sentry UI で当該 Issue を Resolve → smoke 再実行 → `prod-regression` rule (環境を一時的に staging で同様の rule を作って確認) が発火し Slack に届くことを確認
5. Release Health の Sessions が 0 件以上であること、crash-free rate が表示されることを確認

## 検証観点

- `match-maker@<sha>` が Sentry UI の `Releases` 画面に並び、commit list が GitHub から取得できる
- Slack 通知に Suspect Commit 候補が表示される
- Resolved → unresolved の遷移で Slack が再投稿される
- Spike Protection が ON で Free quota の上限に張り付かない (1 日放置で確認)
- Data Scrubbing で email / IP が `[Filtered]` 表示になる
- `traces_sample_rate=0.0` が維持され、performance event が送信されていない (G5 NO の保証)
- `make lint && make test` が全て pass する (Phase 1 の変更が壊れていないこと)

## 不整合・未決事項

- **deploy infra (ECR / ECS / IAM / Secrets Manager) は既存 `ecr.yaml` workflow が前提とする状態が repo 内に整っている**。ただし以下の前提変更が今回の追加で必要となる:
  - ECS task 実行ロール `meshica-<env>-task-exec-role` への `secretsmanager:GetSecretValue` 権限付与
  - AWS Secrets Manager に `meshica-<env>-sentry-dsn` の作成
  これらが未整備のまま workflow を回すと ECS task が起動できず deploy が壊れるため、Tier A.5 を **必ず Tier C より前に** 完了させる
- **当初予定していた `match-maker-deploy.yaml` は redundant** だったため作成・即削除。Sentry 関連 step は既存 `ecr.yaml` の `python-image` job に統合した
- **Slack channel 名 `#alerts-matchmaker-prod` は仮称**。実 channel の作成・命名は別途チーム合意が必要。決定までは `staging-debug` rule のみ稼働させ、`prod-`* rule は draft (disabled) で保存する
- **Sentry org の plan / quota** が free か paid か未確認。Spike Protection は plan に依存しないので問題ないが、Sessions 集計が free で利用可能かは UI 確認が必要
- **`SENTRY_AUTH_TOKEN` の発行** は Sentry org の Owner 権限で行う必要がある。今のオペレータが Owner でない場合は事前依頼が必須
- **既存 production / staging で稼働している ECS task は SENTRY_DSN を持っていない (= 本番で Sentry が動作していない可能性が高い)**。本計画の deploy 後初めて本番から event が届く状態になる前提で Alert Rule の通知量を観察する

## ロールバック方針

- workflow が誤動作した場合、`workflow_dispatch` トリガーは手動なので追加実行を停止すれば被害は止まる
- Sentry 側の release 登録は `sentry-cli releases delete <release>` で個別削除可能
- Alert Rule 変更は Sentry UI から rollback 可能 (各 rule の change history)
- Phase 1 のコード変更は test 130+ 件で守られている。問題があれば revert 1 commit で戻せる

## 参考

- 直前の Phase 1 PR: `ml/match-maker/src/sentry_observer.py` (`service` tag / `before_send` / 起動 `capture_message` 撤去)
- 関連 docs: `ml/match-maker/AGENTS.md`、`ml/AGENTS.md`、ルート `AGENTS.md`
- Sentry Slack 通知の挙動 (Personal vs Alert Rule) は本計画前のヒアリング結果に依る

