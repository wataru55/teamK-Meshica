Please also reference the following rules as needed. The list below is provided in TOON format, and `@` stands for the project root directory.

rules[1]{path}:
  @.opencode/memories/code_review_rule.md

# overview.md

この内容の管理上の正本は `.rulesync/rules/overview.md` です。
標準のルート AI 入口文書は `AGENTS.md` です。
`CLAUDE.md` と `GEMINI.md` は同内容のルート入口として使います。

このファイルは、AI が最初に読む短い目次です。

- `mobile/`
- `backend/`
- `ml/`

## 最初に読む順番

1. `ARCHITECTURE.md`
2. `README.md`
3. `docs/design-docs/index.md`
4. `docs/WORKFLOW.md`
5. `docs/STATUS.md`
6. 必要に応じて `docs/PRODUCT_SENSE.md` と `docs/MVP_SCOPE.md`
7. 対象領域または対象サブプロジェクトの入口文書（`AGENTS.md` / `ARCHITECTURE.md` / `docs/README.md`）
8. 関連する `docs/product-specs/` と `docs/exec-plans/`

## タスクの振り分け

- 画面、導線、表示状態、通知、ユーザー操作は `mobile/`
- API、認証、セッション、永続化、チャットルーム生成、業務ルールは `backend/`
- マッチングロジック、評価、特徴量、推薦ロジックは `ml/`

## 編集範囲

- 単一領域タスクでは、その領域フォルダ配下だけを編集する
- 他領域が必要なら、現在の領域 docs に依存関係として記録する
- shared な AI ルールを変えるときは、生成先ではなく `.rulesync/rules/` とルート `docs/` を更新し、その後 `rulesync generate --config rulesync.jsonc` で入口文書を再生成する

## 共有 docs の役割

- `docs/PRODUCT_SENSE.md`: プロダクト意図
- `docs/MVP_SCOPE.md`: MVP の共通スコープ
- `docs/product-specs/`: 機能仕様
- `docs/STATUS.md`: 現在の進捗
- `docs/exec-plans/`: 実行計画
- `docs/WORKFLOW.md`: AI 運用手順

## 重要ルール

- 会話よりリポジトリ内 markdown を正とする
- ルート AI 入口文書に詳細を書きすぎず、知識は `docs/` に残す
- 期待した入口文書や参照先が見つからなければ、黙って補完せず不整合として報告する
- 大きい変更の前には `docs/exec-plans/active/` を更新する
- プロダクトの全体像・仕様・方向性に迷ったら、まず `wiki/` を参照する。それでも判断がつかない場合は必ずユーザーに確認する。AI が勝手に決めることは絶対に禁止
