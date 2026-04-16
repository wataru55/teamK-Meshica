# backend領域ガイド

この領域は、`Meshica` のサーバーサイドシステムを担当します。

## 技術選定

- 言語: Go
- FW: Echo
- ORM: sqlx（SQL ファースト、クエリを直接記述する）
- 監視: ADOT (AWS Distro for OpenTelemetry)

## 対象範囲

- API 設計
- PERMAN 認証によるログイン・ログアウト
- セッション管理
- マッチ生成（ml 領域との連携）
- チャットルーム作成・リアルタイム通信
- 永続化
- provider 連携（CA 社内システム: nasca・Telma・Ringy 等）
- 必要に応じた管理機能や運用機能

## ルール

- 業務ロジックは provider adapter ではなく domain layer に置く
- 横断インフラ（DB, HTTP client, logging 等）は provider module 経由で入れる
- `mobile` と `ml` の両方に対する API 契約を明示する
- セキュリティ上の前提は shared docs に残す
- 単一領域タスクでは `backend/` 配下だけを編集する

## この領域で必要な文書

- ドメイン境界
- request / response 契約
- failure mode と recovery 方針
- 機微データや権限制御のルール
- マッチングとチャットの信頼性要件

## まず読むもの

1. ルートの AI 入口文書（標準: `../AGENTS.md` / Claude: `../CLAUDE.md` / Gemini: `../GEMINI.md`）
2. `ARCHITECTURE.md`
3. `../docs/PRODUCT_SENSE.md`
4. `../docs/MVP_SCOPE.md`
5. `../docs/SECURITY.md`
6. `../docs/RELIABILITY.md`
7. 関連する execution plan

## 想定ディレクトリ

```text
backend/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  src/
```
