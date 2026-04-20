# Dart コーディング規約

## 基本ガイドライン

- **コメント（dartdoc）:** public な Widget / Notifier / UseCase / Repository interface / DomainModel には `///` で dartdoc を**日本語で**書く。引数や戻り値の意図が自明でない場合のみ引数説明を添える。private な helper は任意。
- **ウィジェット構造:** ウィジェットはウィジェットを返す関数ではなく、クラスとして定義すること。
- **ウィジェットの使い分け:** `StatefulWidget` は原則使用しない。以下の方針でクラスを選択する:
  - 状態なし・Riverpod 不使用: `StatelessWidget`
  - Riverpod を参照する: `ConsumerWidget`
  - Riverpod と `flutter_hooks` を併用する: `HookConsumerWidget`
  - `flutter_hooks` のみを使う: `HookWidget`
  - 例外: Hooks で包むのが著しく困難な場合（プラットフォームチャネルの複雑初期化、特殊な `AnimationController` など）に限り `StatefulWidget` を認める。PR 説明に理由を明記する。
- **Lint ルール:** `analysis_options.yaml`（`flutter_lints` 標準 + 将来の追加ルール）に従うこと。

## Riverpod アノテーション運用

- **`riverpod_generator` を用いる:** Provider や Notifier は原則 `@riverpod` アノテーションで生成する。手書きの `Provider`/`StateNotifierProvider` は新規に作成しない。
  - ただし、DI 用の Provider にはアノテーションを使用せず、`Provider` クラスで直接定義してよい。
- **ライフサイクルの使い分け:**
  - 画面に閉じた ViewModel / Notifier は `@riverpod`（自動 dispose）を使用する。
  - アプリ全体で保持し続けたいグローバル Provider は `@Riverpod(keepAlive: true)` を指定する（例: `loginAccountInfoProvider`）。
- **配置場所:**
  - 画面ローカル: `lib/presentation/pages/<feature>/state/`
  - グローバル: `lib/presentation/shared/`

### Action Provider の命名規約

UI の状態（一覧データ・フォーム入力値など）とは切り離し、**処理の実行とローディング / エラー管理のみを担う Provider** は `<動詞名>ActionProvider` という命名にする。

- **命名:** `hogehogeActionProvider`（例: `sendMessageActionProvider`, `deletePetActionProvider`, `submitApplicationActionProvider`）
- **責務:** 非同期処理（API 呼び出し等）の実行と、その `AsyncValue<void>` によるローディング・エラー状態の提供に限定する。データ保持・画面状態は別の ViewModel / Provider に持たせる。
- **Controller との使い分け:**
  - 画面に保持すべき状態（一覧、詳細、フォーム等）は通常の ViewModel = Controller（`<feature>AsyncNotifier`）に置く。
  - 「押下 → 実行 → 完了 / 失敗」のような一過性のアクションは `ActionProvider` を使う。
  - Controller 側に `submit()` を持たせるのは、送信後の結果が画面状態に残る場合のみ。結果を破棄して別画面へ遷移するだけのアクションは `ActionProvider` に寄せる。
- **UI 側でのハンドリング:** `lib/presentation/extension/widget_ref_ex.dart` の `WidgetRefEx.handleAsyncValue` を通して扱う。この拡張がローディング表示・完了スナックバー・エラーダイアログを一括でハンドリングするため、画面側で `AsyncValue` を直接 `listen` しない。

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

## API 通信について

API 通信は `connect` を用いて行います。connect 定義は `mobile/lib/data/service/connect` 内で定義しています。

## BuildContext の非同期使用

- `await` を挟んだあとに `BuildContext` を使う場合は、必ず `mounted` ガードを入れる。
- `use_build_context_synchronously` の Lint 警告を握り潰さない。

```dart
Future<void> onSubmit() async {
  await controller.submit();
  if (!context.mounted) return;      // ✅ await 後に必ずガード
  context.pop();
}
```

## l10n 方針

> ステータス: 骨格のみ。採用 package と正式配置は導入時に決定。TODO(未決定, mobile 担当)

- ユーザーに見える文字列はハードコーディング禁止。l10n 経由で参照する。
- 配置場所は `lib/l10n/` を想定（package / ツール選定は別タスク）。
- エラー文言・バリデーション文言・スナックバー文言も l10n の対象。
- 採用 package が決まるまでの暫定: 文字列をまとめる定数ファイルを機能近傍に置き、l10n 導入時に一括置換できる粒度で書く。

## エラーハンドリング基本原則

レイヤ別のエラー処理方針は `error_handling.md` を参照。本節は Dart 言語としての catch の書き方ルールに限定する。

- `on` 句のない `catch` は使用しないこと（AVOID）。
- `on` 句のない `catch` でエラーを握り潰さないこと（DON'T）。
- プログラム的なエラーにのみ `Error` を実装したオブジェクトをスローすること（DO）。
- `Error` またはそれを実装した型を明示的に `catch` しないこと（DON'T）。
- キャッチした例外を再スローする場合は `rethrow` を使用すること（DO）。

### catch 句の書き方（具体例）

```dart
// NG: on 句なし
try {
  await repository.fetch();
} catch (e) {           // ❌ 型指定なし
  ...
}

try {
  await repository.fetch();
} catch (e, _) {        // ❌ 握り潰し
}

// OK: 対象とする例外型を on 句で明示
try {
  await repository.fetch();
} on HogeHogeException catch (e) {
  ...
}
```
