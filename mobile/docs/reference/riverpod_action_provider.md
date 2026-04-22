# Action Provider 運用

一過性アクション（「押下 → 実行 → 完了 / 失敗」）の Provider 命名規約と UI 側ハンドリングの詳細。

上位ルールは `../rules/coding.md` の Riverpod 節。

## 命名規約

UI の状態（一覧データ・フォーム入力値など）とは切り離し、**処理の実行とローディング / エラー管理のみを担う Provider** は `<動詞名>ActionProvider` という命名にする。

- **命名:** `hogehogeActionProvider`（例: `sendMessageActionProvider`, `deletePetActionProvider`, `submitApplicationActionProvider`）
- **責務:** 非同期処理（API 呼び出し等）の実行と、その `AsyncValue<void>` によるローディング・エラー状態の提供に限定する。データ保持・画面状態は別の ViewModel / Provider に持たせる。

## Controller との使い分け

- 画面に保持すべき状態（一覧、詳細、フォーム等）は通常の ViewModel = Controller（`<feature>AsyncNotifier`）に置く。
- 「押下 → 実行 → 完了 / 失敗」のような一過性のアクションは `ActionProvider` を使う。
- Controller 側に `submit()` を持たせるのは、送信後の結果が画面状態に残る場合のみ。結果を破棄して別画面へ遷移するだけのアクションは `ActionProvider` に寄せる。

## UI 側のハンドリング

- `lib/presentation/extension/widget_ref_ex.dart` の `WidgetRefEx.handleAsyncValue` を通して扱う。
- この拡張がローディング表示・完了スナックバー・エラーダイアログを一括でハンドリングするため、画面側で `AsyncValue` を直接 `listen` しない。

```dart
// 画面の build 内で監視をセットアップ
ref.handleAsyncValue<void>(
  xxxActionProvider,
  complete: (context, _) => context.pop(),
  completeMessage: '保存しました',
);

// 実行はボタン押下などから
ref.read(xxxActionProvider.notifier).run(...);
```

## ページ描画との使い分け

- ページ描画の loading / error / data 分岐は `AsyncValue.when` を使う（`../rules/coding.md`）。
- 一過性アクションの完了 / 失敗は `handleAsyncValue` を使う。
- この 2 つを同じ画面で併用してよい。目的ごとに Provider を分けること。
