# 2026-04-17 Aurora migration runner

## 目的

- Aurora Serverless v2 に対して `backend/migrations/` を安全に適用できる運用導線を追加する
- GitHub Actions から実行できるようにする

## 方針

- GitHub-hosted runner から private subnet の Aurora へ直接接続しない
- GitHub Actions は OIDC で AWS 権限を取得し、VPC 内の ECS/Fargate one-shot task を起動する
- DB secret の値は GitHub Actions で読まず、ECS task が Secrets Manager から直接受け取る
- migration 実体は `deploy/go/Dockerfile` に同梱した `sql-migrate` と `backend/migrations/` を使う
- 既存 migration が PostgreSQL 方言前提なので、Aurora は `aurora-postgresql` 前提で揃える

## 編集範囲

- `backend/`
- `.github/workflows/`
- `.github/task-definitions/`
- `deploy/go/`
- `infra/env/dev/`
- `infra/env/dev-ecr/`

## 完了条件

- Aurora module が dev 環境で有効化されている
- Actions から migration task を起動できる
- backend 側の migration 手順に Aurora 実行方法が反映されている
