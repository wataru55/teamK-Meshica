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
- UI の実装を行うときは、必ず `mobile/docs/DESIGN.md` を参照する
- 親 issue や design doc を mobile 実装へ分解するときは、`mobile/docs/task_decomposition.md` を参照する

## まず読むもの

1. ルートの `AGENTS.md`（`../AGENTS.md`）
2. `ARCHITECTURE.md`
3. `docs/README.md`
4. `../docs/PRODUCT_SENSE.md`
5. `../docs/MVP_SCOPE.md`
6. `../docs/FRONTEND.md`
7. `../docs/RELIABILITY.md`
8. 関連する `../docs/exec-plans/active/` 配下の execution plan

## タスク別の追加参照

- UI 実装: `docs/DESIGN.md`
- 実装配置と責務: `docs/architecture.md`、`docs/directory_structure.md`
- 失敗設計: `docs/error_handling.md`
- 親 issue / design doc の分解: `docs/task_decomposition.md`

## 想定ディレクトリ

```text
mobile/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  lib/
  test/
```
