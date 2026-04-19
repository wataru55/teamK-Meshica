# Backend

このディレクトリは Go で実装するバックエンド領域です。
前提アーキテクチャは Clean Architecture + DDD、リポジトリ構成はモノレポです。

現時点では実装より先に、ハーネスエンジニアリングを進めるための基礎ドキュメントを配置しています。
実装着手前後で前提が変わる可能性があるため、固有仕様が未確定の箇所は `TBD` として管理します。

## ドキュメント一覧

- [ハーネスエンジニアリング方針](./docs/harness-engineering.md)
- [バックエンドアーキテクチャ](./docs/backend-architecture.md)
- [開発ワークフロー](./docs/development-workflow.md)

## 想定する責務

- ドメインモデリング
- ユースケース実装
- インフラ実装
- API / 非同期処理 / バッチなどのエントリポイント管理
- テスト、監視、運用を見据えた設計

## 方針

- ドメイン知識はドメイン層に閉じ込める
- 依存は外側から内側へ向ける
- 集約、値オブジェクト、ドメインサービスなど DDD の基本要素を明示的に扱う
- フレームワーク都合をアプリケーションコアへ持ち込まない
- モノレポ内の他システムとの境界は明文化して扱う

## ローカル開発用 Docker

ECS タスク用のイメージは `deploy/go/dockerfile` を使います。
ローカルで Go backend を開発するときは、ホットリロード付きの `backend/dockerfile` を使います。

`backend/dockerfile` は `air` を同梱しており、`backend/` を bind mount した状態で `src/` と `gen/` 配下を監視して自動で再ビルド・再起動します。
Docker bind mount 上でも安定するように、`backend/.air.toml` では `poll = true` を有効にしています。

例:

```bash
docker build -f backend/dockerfile -t meshica-backend-dev .
docker run --rm -it \
  -p 8080:8080 \
  -p 50051:50051 \
  -v "$(pwd)/backend:/app" \
  meshica-backend-dev
```

`docker compose` で使う場合も、Dockerfile だけ `backend/dockerfile` に切り替えて同じように `./backend:/app` を mount すれば、保存時に自動反映されます。

## DB migration

`sql-migrate` は `backend/tools/sql-migrate` からビルドし、`backend/Makefile` 経由で使います。
`.env.local` がなくても、現在の shell に入っている `DB_HOST` / `DB_PORT` / `DB_USER` / `DB_PASSWORD` / `DB_NAME` をそのまま参照できます。

例:

```bash
cd backend
DB_HOST=127.0.0.1 DB_PORT=5432 DB_USER=meshica DB_PASSWORD=meshica_dev_password DB_NAME=meshica make migrate/up
make migrate/new NAME=create_users_table
make migrate/status
```

`docker compose up postgres` でローカル PostgreSQL を起動している場合は、上記の値でそのまま接続できます。

Aurora Serverless v2 に対しては `ENV=development` と `DB_SSLMODE=require` を使います。

```bash
cd backend
DB_HOST=<aurora-endpoint> \
DB_PORT=5432 \
DB_USER=meshica_admin \
DB_PASSWORD=<secret> \
DB_NAME=app \
DB_SSLMODE=require \
make migrate/up ENV=development
```

GitHub Actions から実行する場合は `.github/workflows/backend-db-migrate.yaml` を `workflow_dispatch` で起動します。Aurora は private subnet にいるため、Actions runner から直接接続せず、VPC 内の ECS/Fargate one-shot task で migration を実行します。DB 認証情報は GitHub Actions が読まず、ECS task が Secrets Manager から直接注入を受けます。

## 今後この README に追記するもの

- 実際のディレクトリ構成
- 起動方法
- テスト実行方法
- 利用する主要ライブラリ
- Bounded Context 一覧
