# Backend local OTel to X-Ray

## Goal

ローカルで Go backend と AWS OTel Collector サイドカーを起動し、`GetUserProfile` RPC のテレメトリを AWS X-Ray に送信できる状態にする。

## Scope

- `backend/` 配下に OTel SDK 初期化を追加する
- `GetUserProfile` の handler / usecase / repository だけを手動計装する
- ルート `docker-compose.yaml` に AWS OTel Collector を定義する
- AWS 認証操作は人間がターミナルで行うため、AI は実行しない

## Dev ECS Extension

- dev の Go ECS task definition に ADOT Collector sidecar を追加する
- Go API は同一 Fargate task 内の Collector に `localhost:4317` で OTLP/gRPC を送信する
- ADOT Collector は AWS 提供の `/etc/ecs/ecs-default-config.yaml` を使い、OTLP metrics/traces を CloudWatch Metrics / X-Ray に送る
- Collector が AWS API に書き込めるよう task role に X-Ray / CloudWatch Logs / CloudWatch Metrics 権限を追加する

## Out of Scope

- 全 RPC の計装
- DB ドライバ全体の自動計装
- AWS 認証、AWS CLI 操作、X-Ray コンソール確認
