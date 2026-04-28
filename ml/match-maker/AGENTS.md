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
- 処理単位は原則 class で表現する。状態と振る舞いをまとめた class を優先し、module-level の pure 関数の羅列は避ける
  - 例外: 1〜2 行の純粋ヘルパー、データクラス、定数
  - module 内に複数の関数が並ぶときは、責務を体現する class に集約することを検討する
  - 1 回の処理実行ごとに状態を持つ場合は、専用の executor class (例: `_GroupingExecution`) として表現する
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
