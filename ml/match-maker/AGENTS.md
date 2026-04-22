# ml領域ガイド

この領域は、`Meshica` のマッチメイキング機能を担当します。

## 技術選定

Python / uv / ruff / ty / pytest / gRPC / Pydantic / SQLAlchemy / OpenTelemetry SDK / LangGraph / ECS Fargate / Amazon Bedrock AgentCore / Ruri / OpenAI API

## 対象範囲

| 機能 | MVP | 概要 |
|---|---|---|
| マッチメイキング | Yes | 参加ユーザーをランダムシャッフルで組み合わせる。データ収集・学習・モデル訓練は不要 |

## ルール

- MVP であってもリリース品質を維持する。「とりあえず動く」コードは許容しない
  - ruff lint / pytest を必ず通すこと
  - 抽象化・命名・責務分離を手を抜かない
  - MVP ではシンプルさを最優先にする
- backend との契約（入力・出力）は docs に明記する
- 将来のレコメンド化に備えて、マッチング I/F は抽象化しておく
- backend の undocumented field に依存しない
- マッチングが失敗したときの fallback を docs に残す
- 単一領域タスクでは `ml/` 配下だけを編集する

## まず読むもの

1. ルートの `AGENTS.md`（`../../AGENTS.md`）
2. `../AGENTS.md`
3. `../../ARCHITECTURE.md`
4. `../docs/README.md`
5. `../../docs/PRODUCT_SENSE.md`
6. `../../docs/MVP_SCOPE.md`
7. `../docs/matchmaking-mvp.md`
8. 関連する execution plan
