# ml領域ガイド

この領域は、`Meshica` のマッチメイキング・AI エージェント機能を担当します。

## 技術選定

Python / uv / ruff / ty / pytest / gRPC / Pydantic / SQLAlchemy / OpenTelemetry SDK / LangGraph / ECS Fargate / Amazon Bedrock AgentCore / Ruri / OpenAI API

## 対象範囲

| 機能 | MVP | 概要 |
|---|---|---|
| マッチメイキング | Yes | 参加ユーザーをランダムシャッフルで組み合わせる。データ収集・学習・モデル訓練は不要 |
| お店候補提案 | No | ユーザー群の特性に応じた飲食店を提案する AI エージェント |
| トピック候補提案 | No | ユーザーのプロフィールに応じた話題を生成する AI エージェント |

## ルール

- MVP ではシンプルさを最優先にする
- backend との契約（入力・出力）は docs に明記する
- 将来のレコメンド化に備えて、マッチング I/F は抽象化しておく
- backend の undocumented field に依存しない
- マッチングが失敗したときの fallback を docs に残す
- 単一領域タスクでは `ml/` 配下だけを編集する

## まず読むもの

1. ルートの AI 入口文書（標準: `../AGENTS.md` / Claude: `../CLAUDE.md` / Gemini: `../GEMINI.md`）
2. `ARCHITECTURE.md`
3. `../docs/PRODUCT_SENSE.md`
4. `../docs/MVP_SCOPE.md`
5. 関連する execution plan
