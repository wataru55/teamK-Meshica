# 開発ワークフロー

## 目的

この文書は、`backend` の実装・テスト・レビューをぶらさずに進めるための共通ルールを定義します。
コードが増えるほどローカル最適化が起きやすいため、最初に最低限の作法を決めます。

## 基本フロー

1. 対象 Bounded Context とユースケースを明確にする
2. 変更がドメイン変更か、I/F 変更か、インフラ変更かを切り分ける
3. 依存ルールに沿って実装する
4. 必要なテストを追加する
5. 文書更新が必要なら同じ PR に含める

## 実装開始時の確認項目

- どの Context の変更か
- Aggregate の境界は何か
- 不変条件はどこで保証するか
- transaction 境界はどこか
- 外部 I/F への影響はあるか
- 後方互換性を壊さないか

## テスト方針

### Unit Test

対象:

- domain
- usecase
- pure function
- mapper の一部

観点:

- 正常系
- 不変条件違反
- 境界値
- 分岐網羅より業務ルール網羅

### Integration Test

対象:

- repository 実装
- DB 接続
- 外部 API client
- message broker 連携

観点:

- 契約どおりの入出力
- リトライや失敗時の挙動
- transaction / rollback

### Contract Test

対象:

- 他サービスとの API / event 接続

観点:

- schema 互換性
- 必須項目
- versioning

## レビュー観点

PR では以下を優先して確認します。

1. ドメイン知識が適切な層にあるか
2. 依存方向が壊れていないか
3. Aggregate 境界が不自然でないか
4. primitive な値が無制限に流れていないか
5. エラー設計が曖昧でないか
6. observability を後付けしづらい構造になっていないか
7. テストが仕様の意図を表しているか

## Definition of Done

変更は以下を満たしてから完了とします。

- 実装が責務ごとに適切な層へ置かれている
- 新しい業務ルールに対応するテストがある
- 既存 I/F を壊す場合は明示されている
- 必要な文書更新が含まれている
- `TBD` にすべき未確定事項が放置されていない

## 失敗しやすいパターン

- handler に業務ロジックを書き始める
- repository 実装にドメイン判断を混ぜる
- usecase が肥大化し transaction script になる
- shared に何でも集めて境界が崩れる
- entity が単なるデータ構造になり不変条件が消える

## 固定コマンド

- migration

```bash
cd backend
make migrate/up ENV=local
make migrate/down ENV=local
make migrate/new NAME=create_users_table
make migrate/status ENV=local
```

`ENV=local` のときは `.env.local` を読み込みます。ない場合は現在の shell 環境変数をそのまま使います。

Aurora Serverless v2 に適用するときは PostgreSQL + TLS 前提で次を使います。

```bash
cd backend
DB_HOST=<aurora-endpoint> DB_PORT=5432 DB_USER=meshica_admin DB_PASSWORD=<secret> DB_NAME=app DB_SSLMODE=require make migrate/up ENV=development
```

GitHub Actions 経由では `backend-db-migrate` workflow が ECS/Fargate one-shot task を起動して同じコマンドを実行します。DB 認証情報は Actions で展開せず、ECS task に Secrets Manager から直接注入します。

今後この文書には次も追記します。

- `go test` の実行単位
- lint コマンド
- code generation コマンド
- mock 生成コマンド
- ローカル起動コマンド

## ADR 運用

以下のような判断は ADR 化を推奨します。

- フレームワーク採用
- DB / queue / cache の採用
- Bounded Context の分割変更
- transaction 戦略の変更
- API / event versioning の方針変更

ADR を残すことで、後から「なぜそうしたか」をハーネス側でも参照できるようにします。
