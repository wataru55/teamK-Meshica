# ML Python Multi-Container Serving Exec Plan

- Status: Active
- 作成日: 2026-05-01
- Design doc: [docs/design-docs/ml-python-multi-container-serving.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/design-docs/ml-python-multi-container-serving.md)
- 関連 issue: TBD

## 目的

`destination-recommender` と `topic-generator` を既存 Python ECS service の task definition に複数 container として同居させ、800 users/day 想定の dev / MVP 初期環境で gRPC serving できる状態にする。

## 対象範囲

- `ml/destination-recommender/Dockerfile` を使った image build / push
- `ml/topic-generator/Dockerfile` を使った image build / push
- `meshica-python-<env>-task` の multi-container 化
- Service Connect alias 追加
- Python ECS security group の port 追加
- Aurora allowed security group 追加
- backend の destination recommender endpoint 設定
- ECS secrets / environment 追加

## スコープ外

- 個別 ECS service 分離
- topic-generator の backend 呼び出し実装
- proto 変更
- production autoscaling 設計
- 推薦品質改善

## 前提

- 既存 `python-ml` は `python:50051` として match-worker から利用されている。
- destination-recommender は default port が 50051 のため ECS では 50052 で起動する。
- topic-generator は default port が 50053。
- LLM / Google Maps API keys は Terraform state に平文保存しない。
- 利用想定は 800 users/day。4 人 party 換算では約 200 party/day であり、初期は desired count 1、task resource `2048/4096` を基準にする。

## issue 対応範囲

- 親 issue: TBD
- 今回の実装単位: ECS deploy 基盤
- 後続 issue 候補:
  - topic-generator backend integration
  - ML services ECS service split
  - gRPC health check / observability hardening

## 実施ステップ

1. ECR repository を追加する。
   - `meshica-<env>-destination-recommender`
   - `meshica-<env>-topic-generator`
2. GitHub Actions の image build / push に 2 image を追加する。
3. `.github/task-definitions/python-task-def.json` を multi-container 化する。
4. Terraform の `local.python_container_definition` を multi-container 化する。
5. Python task resource を `2048/4096` へ増やす。
6. `destination-recommender` container を `--port 50052` で起動する。
7. `topic-generator` container に `GRPC_PORT=50053` を設定する。
8. Service Connect に alias を追加する。
   - `destination-recommender:50052`
   - `topic-generator:50053`
9. Python ECS security group ingress に `50052`, `50053` を追加する。
10. Aurora allowed security group に Python ECS security group を追加する。
11. ECS secrets に DB secrets と API keys を追加する。
12. backend go container に destination recommender env を追加する。
    - `DESTINATION_RECOMMENDER_PROVIDER=grpc`
    - `DESTINATION_RECOMMENDER_ENDPOINT=destination-recommender:50052`
13. dev 環境へ deploy する。
14. ECS logs / Service Connect / backend API 経由で疎通確認する。

## 検証観点

- Terraform plan で意図しない destructive change がない。
- 3 image が ECR に push される。
- ECS task が 3 container で起動する。
- `python-ml` が既存 `match-worker` から呼べる。
- `destination-recommender` が backend から呼べる。
- `topic-generator` が gRPC client から呼べる。
- Aurora 接続が成功する。
- Anthropic / Google Maps API key が container に渡る。
- CloudWatch Logs で container ごとの log が追える。
- task restart / OOM が発生しない。
- 800 users/day の想定ピークで gRPC latency / LLM timeout / memory utilization が許容範囲に収まる。

## 未確定事項

- API key secret value の投入手順。
- 800 users/day のピーク集中率。
- topic-generator の product integration timing。
- gRPC health check を今回入れるか後続に回すか。

## 進捗メモ

- 2026-05-01: 方針を 1 task definition / 3 containers / 3 ports として確定。
- 2026-05-01: design doc と exec plan を作成。
- 2026-05-02: 利用想定を 800 users/day に更新し、初期 resource を `2048/4096` 基準へ変更。
- 2026-05-02: ECR / ECS task definition / Service Connect / security group / Aurora SG / GitHub Actions の実装を追加。deploy 前に Terraform plan と ECS 起動確認が必要。
