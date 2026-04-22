# mobile領域ガイド

この領域は、`Meshica` のユーザー向けアプリ体験を担当します。

## 技術選定

- 言語 / FW: Dart / Flutter（iOS / Android 両プラットフォーム対応）
- CI: GitHub Actions
- CD: GitHub Actions + Fastlane + Firebase Distribution
- 状態管理: Riverpod + Flutter Hooks（画面内と外で状態管理を分割）
- ルーティング: go_router（Navigator 2.0 対応、Flutter 公式）
- データモデル: freezed + json_serializable（コード自動生成）
- API クライアント: connectrpc（Connect プロトコルで backend 契約を型安全に扱う RPC クライアント）

## 対象範囲

- オンボーディングと参加導線
- メールアドレス / パスワードによるログイン画面
- ランチマッチ参加導線
- マッチ結果画面
- チャット導線、またはチャット画面への遷移
- 通知、loading、empty、error 状態

## この領域で残すべき成果物

- ユーザージャーニー
- 画面一覧
- 重要フローの状態遷移図
- mobile 視点で必要な API 契約
- frontend 検証観点

## ルール

- backend の response は契約として扱い、暗黙仕様を UI 側で作らない
- 初回利用、再訪、loading、empty、failure の状態を docs に残す
- 重要な selector、analytics event、observable state を明示する
- 他領域への API 要求は prompt ではなく docs に残す
- 単一領域タスクでは `mobile/` 配下だけを編集する
- UI の実装を行うときは、必ず `docs/reference/DESIGN.md` を参照する
- 親 issue や design doc を mobile 実装へ分解するときは、`docs/reference/task_decomposition.md` を参照する

## まず読むもの

1. ルートの `AGENTS.md`（`../AGENTS.md`）
2. `ARCHITECTURE.md`
3. `docs/README.md`
4. `docs/rules/`（Flutter 実装タスクやレビューを行う場合は **必ず** ロードする）
   - `docs/rules/coding.md`
   - `docs/rules/architecture.md`
   - `docs/rules/layout.md`
   - `docs/rules/errors.md`
   - `docs/rules/testing.md`
   - `docs/rules/review.md`
5. `../docs/PRODUCT_SENSE.md`
6. `../docs/MVP_SCOPE.md`
7. `../docs/FRONTEND.md`
8. `../docs/RELIABILITY.md`
9. 関連する `../docs/exec-plans/active/` 配下の execution plan

## タスク別の追加参照

- UI 実装: `docs/reference/DESIGN.md`
- 実装配置と責務: `docs/rules/architecture.md`、`docs/rules/layout.md`
- 失敗設計: `docs/rules/errors.md`、詳細は `docs/reference/exception_types.md`
- 親 issue / design doc の分解: `docs/reference/task_decomposition.md`
- Action Provider / 一過性アクション: `docs/reference/riverpod_action_provider.md`
- LocalStorage 配置: `docs/reference/local_storage.md`
- DI / Provider 結線の詳細: `docs/reference/di_provider_layout.md`
- go_router の運用: `docs/reference/routing.md`
- パッケージ一覧: `docs/reference/packages.md`
- Makefile target: `docs/reference/makefile.md`

## 想定ディレクトリ

```text
mobile/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  lib/
  test/
```
