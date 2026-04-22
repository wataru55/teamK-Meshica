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

- ユーザーに見える文字列はハードコーディング禁止。`slang` 経由で参照する。
- 翻訳元ファイルは `lib/i18n/*.i18n.json` に置き、生成結果は `lib/i18n/strings.g.dart` を正とする。
- 生成設定は `slang.yaml` で管理する。
- 翻訳生成は `mise exec -- dart run slang`、全コード生成は `make build-runner` を使う。
- Widget 内では `context.t` を優先し、`BuildContext` を持たない箇所だけ `t` を使う。
- エラー文言・バリデーション文言・スナックバー文言・semantics label も l10n の対象に含める。
- `@Preview(name: ...)`、`ValueKey`、asset path、URL、assert 文などの識別子は l10n 対象外としてよい。

### 翻訳 JSON の構造ルール

- 基本方針は「画面名」でも「品詞」でもなく、「利用コンテキスト単位」で切る。トップレベルキーは `login`、`home`、`matchmaking`、`profileEdit` のように画面や機能のまとまりを優先する。
- 複数画面で同じ意味・同じトーンで再利用する文言だけを `common` に置く。`next`、`cancel`、`retry` のような汎用 UI 文言が対象。
- 日本語がたまたま同じという理由だけで `common` に寄せない。意味や将来の変更タイミングが別なら、各画面配下に置く。
- 画面配下では、文字列の表示位置ではなく役割ごとにネストする。たとえば `validation`、`fields`、`sections`、`dialog`、`empty`、`error`、`cta` のように意味で束ねる。
- key 名は文言そのものではなく用途を表す名前にする。`title1`、`text2`、`buttonLabel` のような曖昧な名前は避け、`validationTitle`、`emptyEmail`、`openChat` のように役割が分かる名前を使う。
- 画面固有の文言はその画面配下に閉じる。例: ログイン入力エラーは `login.validation.*`、プロフィール編集フォームは `profileEdit.fields.*`。
- ナビゲーションやアプリ全体の共通 UI は機能横断の単位で分けてよい。例: タブ文言は `tabs.*`、preview 専用文言は `preview.*`。
- `common` を肥大化させない。3 画面以上で再利用し、今後も同じ意味のまま維持したい文言だけを共通化候補とする。
- 迷ったら「この文言を変更するとき、どの画面の担当者が最初に探すか」で置き場所を決める。最初に探す場所に置けない構造は避ける。

```json
{
  "common": {
    "next": "次へ",
    "cancel": "キャンセル"
  },
  "login": {
    "validationTitle": "入力内容を確認してください",
    "validation": {
      "emptyEmail": "メールアドレスを入力してください。"
    }
  },
  "profileEdit": {
    "fields": {
      "name": "NAME"
    },
    "sections": {
      "profile": "プロフィール"
    }
  }
}
```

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
