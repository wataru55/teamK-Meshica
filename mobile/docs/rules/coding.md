# Dart / Flutter コーディング規約

Flutter 実装タスクで毎回ロードされる規約の正本。
配置ルールは `layout.md`、エラー責務は `errors.md`、テストは `testing.md`、レビュー観点は `review.md` を参照する。

## 基本ガイドライン

- **コメント（dartdoc / inline comment）:** public な Widget / Notifier / UseCase / Repository interface / DomainModel には `///` で dartdoc を**日本語で**書く。inline comment が必要な場合も日本語で書き、読めば分かる処理に説明コメントを足さない。
- **ウィジェット構造:** ウィジェットは、`@Preview` 用のエントリ関数を除き、ウィジェットを返す関数ではなくクラスとして定義する。
- **ウィジェットの使い分け:** `StatefulWidget` は原則使用しない。以下の方針でクラスを選択する。
  - 状態なし・Riverpod 不使用: `StatelessWidget`
  - Riverpod を参照する: `ConsumerWidget`
  - Riverpod と `flutter_hooks` を併用する: `HookConsumerWidget`
  - `flutter_hooks` のみを使う: `HookWidget`
  - 例外: Hooks で包むのが著しく困難な場合（プラットフォームチャネルの複雑初期化、特殊な `AnimationController` など）に限り `StatefulWidget` を認める。PR 説明に理由を明記する。
- **Lint ルール:** `analysis_options.yaml`（`flutter_lints` 標準 + 将来の追加ルール）に従う。
- **DI と状態管理:** DI とアプリケーションを横断する状態管理には Riverpod を用いる。画面内で閉じる一時的 state には `flutter_hooks` を用いる（Widget の使い分けは上記参照、共有 state と画面 state の境界は `architecture.md` を参照）。

## private helper とトップレベル宣言

- **private helper の基準:** private 変数 / 関数 / class は、複数回使う、責務境界を明確にする、または `build` を明らかに読みやすくする場合にのみ導入する。
- **過剰な切り出しを避ける:** 1 回しか使わない短い式や、文脈を離すと逆に読みづらくなる処理は private helper へ逃がさない。
- **page ファイルの基本:** page ファイルは root の public page class を中心に保ち、private widget class の大量定義を避ける。
- **トップレベル宣言の禁止対象:** ファイルルートに mutable な状態変数や画面専用の作業変数を置かない。
- **トップレベル宣言の許容対象:** `Provider`、immutable な `const` / `final` 定数、生成コードの入口、`@Preview` 用の補助定義は許容する。

## Widget / Page の分割方針

詳細な配置ルールは `layout.md`。

- **page は 1 public class を基本にする:** `XxxPage` を root にし、画面全体の責務を持たせる。
- **大きな見た目の塊は component 化する:** セクション、カード、ヘッダー、フォームブロックなどの大きな UI は `ui/components/` に切り出し、ファイルも分ける。
- **private widget class は小さな補助に限定する:** その page でしか使わず、単独ファイルへ切り出すほどではない小さな補助に限って許容する。
- **Widget 関数は禁止する:** `buildHeader()` のような Widget 関数は使わない。例外は `widget_previews` 向けの `@Preview` エントリ関数だけとする。これは Flutter の `widget_previews` 機構が top-level 関数エントリを要求するための技術的制約に基づく例外であり、UI 実装では使わない。

## モデルと表示整形

- **イミュータブルなモデルは基本 `freezed` を使う:** DomainModel、PageState、画面入力モデル、結果モデルなど、等価比較や `copyWith` を必要とする不変モデルは `freezed` を優先する。
- **state モデルを作る基準:** 画面が複数の描画値、送信中フラグ、インラインエラー、派生表示値をまとめて扱う場合は専用の state モデルを作る。
- **state モデルを作らなくてよい場合:** `AsyncValue<DomainModel>` や単一の primitive / enum だけで画面状態を表現できるなら、無理に `*_page_state.dart` を作らない。
- **UI 用の表示整形は extension で行う:** DomainModel の表示専用派生値は Presentation 層の extension で表現する。配置は `layout.md` を参照。
- **不要な `trim` を増やさない:** `trim` は入力必須判定や API 契約境界など、意味が明確な場面に限定する。単なる表示整形のために値を勝手に正規化しない。

## extension の配置

extension は用途ごとに、利用する層の近接ディレクトリへ配置する。専用の共通ディレクトリを前提にしない（詳細は `layout.md`）。

- **presentation 層（画面専用）:** `lib/presentation/pages/<page>/extension/` に置く。画面に閉じる表示整形はここを優先する。
- **presentation 層（複数ページ共有）:** `lib/presentation/shared/<concern>/` 配下に extension 用ファイルを置く。
- **domain 層:** DomainModel や業務 enum に関する extension は `lib/domain/model/` の該当モデル近傍に置く。
- **data 層:** API 契約モデルや生成型に対する extension は、その型を扱う `lib/data/` 配下の近接ディレクトリに置き、data 層の外へ露出させない。
- **core 層:** アプリ基盤（`config` / `theme` / `routing` など）に属する extension のみ `lib/core/<concern>/` 配下に置く。業務知識を持ち込まない。

## Riverpod アノテーション運用

- **`riverpod_generator` を用いる:** Provider や Notifier は原則 `@riverpod` アノテーションで生成する。手書きの `Provider` / `StateNotifierProvider` は新規に作成しない。
  - ただし、DI 用の Provider にはアノテーションを使用せず、`Provider` クラスで直接定義してよい。
- **ライフサイクルの使い分け:**
  - 画面に閉じた ViewModel / Notifier は `@riverpod`（自動 dispose）を使用する。
  - アプリ全体で保持し続けたいグローバル Provider は `@Riverpod(keepAlive: true)` を指定する（例: `loginAccountInfoProvider`）。
- **配置場所:**
  - 画面ローカル: `lib/presentation/pages/<feature>/state/`
  - グローバル: `lib/presentation/shared/`

## Action Provider

一過性アクション用の `<動詞名>ActionProvider` 命名、`handleAsyncValue` の使い方、サンプルコードは `../reference/riverpod_action_provider.md` を参照。

## AsyncValue による画面分岐

- **画面全体の出し分けは `AsyncValue.when` を基本にする:** loading / error / data を root page の近くで明示的に分岐する。
- **`AsyncValue.when` で足りるなら state を増やさない:** 単純な一覧画面や詳細画面では `AsyncValue<T>` をそのまま View の入力として扱ってよい。
- **一過性アクションと混同しない:** ページ描画は `AsyncValue.when`、押下起点の非同期処理は `handleAsyncValue` と使い分ける。

## API 通信

API 通信は `connect` を用いる。connect 定義は `mobile/lib/data/service/connect` 配下に置く。

## BuildContext の非同期使用

- `await` を挟んだあとに `BuildContext` を使う場合は、必ず `mounted` ガードを入れる。
- `use_build_context_synchronously` の Lint 警告を握り潰さない。

```dart
Future<void> onSubmit() async {
  await controller.submit();
  if (!context.mounted) return; // await 後に必ずガード
  context.pop();
}
```

## l10n 方針

> ステータス: 骨格のみ。採用 package と正式配置は導入時に決定。TODO(未決定, mobile 担当)

- ユーザーに見える文字列はハードコーディング禁止。l10n 経由で参照する。
- 配置場所は `lib/l10n/` を想定（package / ツール選定は別タスク）。
- エラー文言・バリデーション文言・スナックバー文言も l10n の対象。
- ただしエラー文言のうち、サーバー文言を第一候補にするケースは `errors.md` の方針に従う。
- 採用 package が決まるまでの暫定: 文字列をまとめる定数ファイルを機能近傍に置き、l10n 導入時に一括置換できる粒度で書く。

## catch 句の書き方

レイヤ別のエラー処理方針は `errors.md`。本節は Dart 言語としての catch の書き方に限定する。

- `on` 句のない `catch` は使用しない（AVOID）。
- `on` 句のない `catch` でエラーを握り潰さない（DON'T）。
- プログラム的なエラーにのみ `Error` を実装したオブジェクトをスローする（DO）。
- `Error` またはそれを実装した型を明示的に `catch` しない（DON'T）。
- キャッチした例外を再スローする場合は `rethrow` を使用する（DO）。

```dart
// NG: on 句なし
try {
  await repository.fetch();
} catch (e) { // 型指定なし
  ...
}

try {
  await repository.fetch();
} catch (e, _) { // 握り潰し
}

// OK: 対象とする例外型を on 句で明示
try {
  await repository.fetch();
} on HogeHogeException catch (e) {
  ...
}
```
