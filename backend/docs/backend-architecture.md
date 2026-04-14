# バックエンドアーキテクチャ

## 前提

- 言語: Go
- 設計: Clean Architecture
- モデリング: DDD
- 構成: モノレポ

この文書は、実装の配置と依存関係の基準を定義します。

## 基本原則

- ビジネスルールは内側に置く
- 外部技術の詳細は外側に置く
- 依存方向は外側から内側のみ
- ドメイン層は他レイヤの事情を知らない
- ユースケースは入出力を調停するが、技術詳細を持たない
- インフラ層は永続化や外部連携を担当する
- インターフェース層は HTTP, gRPC, CLI, Batch, Event Consumer などの入口を担当する

## 推奨レイヤ

### Domain

責務:

- Entity
- Value Object
- Aggregate
- Domain Service
- Repository interface
- Domain Event
- Domain Rule

禁止:

- DB, HTTP, logger, framework への依存
- request / response DTO の混在

### Usecase / Application

責務:

- ユースケースの実行
- transaction 境界の調停
- repository / external service interface の呼び出し
- input / output DTO の定義

禁止:

- SQL や ORM 操作の直接記述
- HTTP 固有の request / response 形式への依存

### Interface / Handler

責務:

- HTTP / gRPC / Message / CLI などの入力変換
- usecase 入出力とのマッピング
- 認証情報や tracing context の橋渡し

禁止:

- ドメインロジックの実装
- 永続化ロジックの実装

### Infrastructure

責務:

- repository 実装
- 外部 API client
- message broker client
- cache
- file storage
- observability adapter

禁止:

- ビジネス判断の内包

## 依存ルール

許可する依存方向は以下です。

- interface -> usecase -> domain
- infrastructure -> domain
- infrastructure -> usecase

避けるもの:

- domain -> infrastructure
- domain -> interface
- usecase -> interface

`infrastructure -> usecase` は、usecase 側に定義された port を実装する用途に限定します。

## DDD の扱い

### Bounded Context

- モノレポでも Bounded Context 単位で責務を切る
- 他 Context の内部モデルを直接参照しない
- Context 間は API, event, published language で接続する

### Aggregate

- 整合性を守る最小単位として設計する
- 1 transaction で変更を完結させる境界を明確にする
- 集約外参照は ID ベースを基本にする

### Value Object

- 不変条件をコンストラクタで保証する
- primitive obsession を避ける

### Repository

- domain / usecase から見える interface として定義する
- 実装詳細は infrastructure に閉じ込める

## モノレポ前提のディレクトリ案

実装開始時の初期案です。実際の境界が見えたら調整します。

```text
backend/
  cmd/
    api/
    worker/
    batch/
  internal/
    shared/
      domain/
      infrastructure/
      observability/
    contexts/
      <context-name>/
        domain/
        usecase/
        interface/
        infrastructure/
  pkg/
  migrations/
  test/
  docs/
```

## 配置ルール

- `cmd/`: 実行エントリポイント
- `internal/contexts/<context-name>/domain`: ドメインモデルと repository interface
- `internal/contexts/<context-name>/usecase`: アプリケーションサービス
- `internal/contexts/<context-name>/interface`: handler, presenter, mapper
- `internal/contexts/<context-name>/infrastructure`: repository 実装、外部連携
- `internal/shared`: 複数 context で共有するがドメイン知識を持たない共通要素
- `pkg`: 外部公開が必要な場合のみ利用。安易に置かない

## 命名方針

- パッケージ名は短く、責務ベースで付ける
- `util`, `common`, `misc` のような曖昧名は避ける
- `service` は domain service / application service のどちらかが分かる命名にする
- DTO は入出力目的が分かる名前にする

## 実装判断の優先順位

判断が割れた場合は以下を優先します。

1. ドメインの整合性を守れるか
2. 依存方向を壊さないか
3. テストしやすいか
4. モノレポ内の境界を明確に保てるか
5. 運用時に追跡しやすいか

## 将来追加する設計文書

- Context map
- API 契約
- Event 契約
- 認証認可設計
- Transaction / consistency 方針
- Error taxonomy
- Observability 設計
