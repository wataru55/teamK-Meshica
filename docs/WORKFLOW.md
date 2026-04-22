# WORKFLOW.md

この文書は、Meshica の AI 駆動開発を安定運用するための基本ワークフローを定義します。

## 基本方針

- 人間が方針を決め、AI が実行する
- 長い指示を一度に渡すより、短い入口とリポジトリ内知識で進める
- 会話で決まったことは、必要なら docs に戻す
- ルート AI 入口文書は百科事典ではなく目次として使う
- ルート AI 入口文書の管理上の正本は `.rulesync/rules/overview.md` とする
- shared な AI ルール変更は、生成先ではなく `.rulesync/rules/` とルート `docs/` で行い、変更後は `rulesync generate --config rulesync.jsonc` で入口文書を再生成する

## AI にタスクを渡す前に確認すること

1. タスクが `mobile`、`backend`、`ml` のどれかを決める
2. 仕様が曖昧なら、まず対象領域の `docs/` に前提を書く
3. 複数領域にまたがる場合は、共有事項をルート `docs/` に書く
4. 大きい変更なら `docs/exec-plans/active/` に計画を書く

## 長時間エージェント向けの入口

長く動く AI は、毎回次の順で文脈を回収する想定です。

1. 現在の作業ディレクトリを確認する
2. 利用中のルート AI 入口文書を読む（標準: `AGENTS.md` / Claude: `CLAUDE.md` / Gemini: `GEMINI.md`）
3. `ARCHITECTURE.md` と `README.md` を読む
4. `docs/design-docs/index.md` と `docs/STATUS.md` を読む
5. タスクが仕様や MVP 判断に触れるなら `docs/PRODUCT_SENSE.md` と `docs/MVP_SCOPE.md` を読む
6. 対象領域または対象サブプロジェクトの `AGENTS.md` / `ARCHITECTURE.md` / `docs/README.md` を読む
7. 関連する `docs/product-specs/`、`docs/exec-plans/`、既知負債を確認する

領域直下に期待した入口文書が無ければ、配下の最も近い入口文書を読み、その不整合を報告する。

## 推奨する repository artifact

- `docs/product-specs/`: 機能仕様
- `docs/exec-plans/active/`: 進行中の実行計画
- `docs/exec-plans/completed/`: 完了済み計画
- `docs/exec-plans/tech-debt-tracker.md`: 既知負債
- `docs/STATUS.md`: 現在の進捗

## 避けるべきこと

- ルート AI 入口文書にすべての背景知識を書くこと
- 他領域の挙動を prompt の中だけで決めること
- リポジトリに残っていない合意を前提に実装を進めること
