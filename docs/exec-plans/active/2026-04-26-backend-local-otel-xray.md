# Backend local OTel to X-Ray

## Goal

ローカルで Go backend と AWS OTel Collector サイドカーを起動し、`GetUserProfile` RPC のテレメトリを AWS X-Ray に送信できる状態にする。

## Scope

- `backend/` 配下に OTel SDK 初期化を追加する
- `GetUserProfile` の handler / usecase / repository だけを手動計装する
- `backend/docker-compose.yml` に PostgreSQL、API、AWS OTel Collector を定義する
- AWS 認証操作は人間がターミナルで行うため、AI は実行しない

## Out of Scope

- 全 RPC の計装
- DB ドライバ全体の自動計装
- AWS 認証、AWS CLI 操作、X-Ray コンソール確認
