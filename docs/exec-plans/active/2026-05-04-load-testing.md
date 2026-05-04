# 2026-05-04 Load Testing Exec Plan

- Status: Active
- 作成日: 2026-05-04
- Design doc: [docs/design-docs/load-testing.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/design-docs/load-testing.md)
- Runbook: [docs/load-testing-runbook.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/load-testing-runbook.md)
- 関連 issue: none
- Owner: TBD

## 目的

8000 人規模の社内導入と 1 日 500 active user の昼ピークを想定し、Meshica の matchmaking / chat / streaming API / match worker がどこまで耐えられるかを段階的に測定する。

初回実施では、最大性能の断定よりも、測定手順、観測項目、停止条件、AWS 上の負荷生成手順を確立することを優先する。

## 対象範囲

- `StartMatchmakingV2`
- `StartMatchmaking`
- `CancelMatchmaking`
- `GetMyMatchmakingStatus`
- `SubscribeMyMatchmakingStatus`
- `SubscribeWaitingUserCount`
- match worker
- backend から ML match-maker への internal gRPC call
- `ListParties`
- `ListPartyParticipants`
- `ListPartyMessages`
- `SendPartyMessage`
- `SubscribeMyMessageEvents`
- load generator EC2 の構築と破棄
- CloudWatch / logs / tracing / DB metrics の確認

## スコープ外

- production への無承認負荷試験。
- 実 user account を使った負荷試験。
- production autoscaling 設計の確定。
- ML algorithm の推薦品質評価。
- 負荷試験用ツールの恒久的な CI 組み込み。

## 前提

- 負荷生成元は会社 AWS account 内の public subnet に一時 EC2 を作る。
- ローカル端末から大量 traffic を送らない。
- 初回は dev / staging を対象にする。
- test users は専用 organization に所属させ、実 user と混ぜない。
- run id を request metadata / log / result file に残す。
- spike scenario は smoke / baseline / realistic peak が安定してから実施する。

## issue 対応範囲

親 issue は未紐付け。

今回の対応範囲は、負荷試験の設計と初回実施手順の確立である。実施後に見つかった bottleneck は、backend / ml / infra / mobile の該当領域で別 issue または別 exec plan に分解する。

## 実施ステップ

1. 試験対象環境を決める。
   - dev / staging / production のどれか。
   - 初回は dev または staging に限定する。
2. 現行 AWS 構成を確認する。
   - VPC
   - public subnet
   - target endpoint
   - ECS service
   - Aurora cluster
   - security group
3. 負荷試験用 test organization と test users を作る。
   - 500 users
   - 1000 users
   - 3000 users
4. 認証 token または session を準備する。
   - script に平文 token を commit しない。
   - Secrets Manager / SSM / 一時 file を使う。
5. 負荷ツールを決める。
   - API ごとの限界測定: `ghz` 候補。
   - end-to-end journey: 独自 Go client または k6 候補。
6. load generator EC2 を作る。
   - public subnet
   - SSM Session Manager 優先
   - 試験用 IAM role
   - 期限 tag
7. 観測 dashboard を準備する。
   - RPC latency
   - 5xx / timeout
   - stream open count
   - worker cycle duration
   - ML call latency
   - Aurora CPU / connection / lock wait
   - ECS CPU / memory / restart
8. smoke scenario を実行する。
   - 10 users
   - 1-2 分
9. baseline scenario を実行する。
   - 50 users
   - 5 分
10. realistic peak scenario を実行する。
    - 500 active users
    - 5 分 ramp-up
    - 10 分 sustain
    - 5 分 ramp-down
11. high peak scenario を実行する。
    - 500 users が 1-3 分以内に start
12. spike scenario の実施可否を判断する。
    - 1 分間に 3000 start request
    - 実施前に停止条件と承認を再確認する。
13. soak scenario を実行する。
    - 200-500 concurrent users
    - 60-120 分
14. 結果を保存する。
    - run id
    - scenario
    - tool output
    - CloudWatch metric screenshot または export
    - 主な bottleneck
    - 次の action
15. cleanup する。
    - load generator EC2 terminate
    - test data cleanup
    - 一時 token 破棄

## 検証観点

- `StartMatchmakingV2` の p50 / p90 / p95 / p99 が取得できる。
- `StartMatchmakingV2` の RPS と saturation point が取得できる。
- `SubscribeMyMatchmakingStatus` の同時接続上限と disconnect rate が取得できる。
- `SubscribeWaitingUserCount` の同時接続上限と fan-out latency が取得できる。
- worker cycle duration と waiting user count の関係が取得できる。
- worker が 10 秒以内に捌ける上限人数が取得できる。
- match 成立から user への通知到達時間が取得できる。
- message API の latency / error rate が取得できる。
- 5xx rate / timeout rate / task restart / DB connection exhaustion が取得できる。
- spike 後に system が自然復旧するか確認できる。

## 未確定事項

- 負荷試験を行う AWS 環境名。
- load generator EC2 の instance type。
- 負荷試験用 user の作成方法。
- 認証 token の一括発行方法。
- `ghz`, `k6`, 独自 Go client のどれを初回の主ツールにするか。
- 既存 observability で足りない metric。
- production 実施が必要になった場合の承認者。

## 進捗メモ

- 2026-05-04: design doc と exec plan を新規作成。
- 2026-05-04: PERMAN 認証を通さない負荷試験方針として、`AUTH_API_AUTH_PROVIDER=stub` の load-test Go ECS service 設計を追加。
- 2026-05-04: dev Terraform に load-test Go ECS service、internal ALB、load generator 用 SG、専用 log group、outputs を追加。GitHub Actions に load-test service 更新 option を追加。
- 2026-05-04: `terraform fmt`、`terraform validate`、YAML parse、task definition JSON parse、`python3 scripts/lint_repo_rules.py` は通過。`terraform plan` は手元の AWS token expired により未実行。
- 2026-05-04: dev Terraform に optional な load generator EC2 module を追加。`enable_loadtest_generator_ec2=true` のときだけ private subnet に SSM 接続用 EC2 を作成する。
- 2026-05-04: 負荷試験ツール選定を runbook に追記。server streaming RPC を扱うため、主ツールは Go 製 `backend/src/cmd/loadtest-runner` とし、k6 / vegeta / ghz は補助用途に限定する方針にした。
- 2026-05-04: `backend/src/cmd/loadtest-runner` を追加。users-file から test users を読み込み、`SubscribeMyMatchmakingStatus` と `StartMatchmakingV2` を並列実行して JSON summary を出力する。
- 2026-05-04: EC2 上での実行手順を runbook に具体化。Mac で Linux binary を build し、S3 経由で load generator EC2 に配布して smoke / 50 / 500 users を順に実行する手順を追加。
- 2026-05-04: `SubscribeMyMatchmakingStatus` 同時 stream 試験の結果記録 doc `docs/load-testing-results/2026-05-04-dev-subscribe-matchmaking-status.md` を追加。
