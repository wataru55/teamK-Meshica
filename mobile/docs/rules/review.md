# Flutter / Dart レビュー規約

AI エージェントがプルリクエストをレビューする際の flutter に関するチェックリスト。
**必須 / 条件付き / lint 委譲** の 3 階層で整理する。
各ルールの本文は `coding.md` / `layout.md` / `architecture.md` / `errors.md` / `testing.md` を参照する。

## 重点観点

1. **バグの起こりにくい設計か** — 境界条件、null 安全、非同期処理の競合、例外経路
2. **可読性・命名** — 意図の伝わる命名、責務の単一性、過度なネストや暗黙の依存がないか
3. **アーキテクチャに準拠しているか** — `architecture.md` に定義されたレイヤ・依存方向に沿っているか
4. **既存ルールへの準拠** — 下記の 3 階層チェックリストを参照

## 必須（毎 PR で確認）

下記はどの PR でも必ず確認し、違反があれば指摘する。

1. ウィジェットが**クラス**で定義されているか（`@Preview` 以外で Widget 関数を使っていないか） → `coding.md`
2. `StatefulWidget` を使っていないか（`StatelessWidget` / `ConsumerWidget` / `HookConsumerWidget` / `HookWidget` のいずれかを使用）→ `coding.md`
3. `on` 句のない `catch` で例外を握り潰していないか → `coding.md` / `errors.md`
4. Repository レイヤーの外に生の外部例外が漏れていないか → `errors.md`
5. ユーザーに見える文字列がハードコーディングされていないか、l10n で管理されているか → `coding.md`
6. ファイルルートに mutable な状態変数や画面専用の作業変数を置いていないか → `coding.md`
7. private helper / private widget class を過剰に切り出していないか、page root が読みやすい形に保たれているか → `coding.md`

## 条件付き（該当コードが PR に含まれる場合のみ確認）

該当コードがなければスキップしてよい。該当コードがあるのに下記ルールに違反していれば指摘する。

- **`AsyncValue` で画面を描画する場合** → `AsyncValue.when` で loading / error / data を明示しているか → `coding.md`
- **押下起点の非同期アクションを実装する場合** → `<動詞>ActionProvider` 命名規約に従い、UI 側で `ref.handleAsyncValue` を通してハンドリングしているか → `../reference/riverpod_action_provider.md`
- **新規 immutable モデルを追加する場合** → `freezed` を使っているか → `coding.md`
- **画面 state を導入する場合** → 複数の描画値・送信中フラグ・インラインエラーなど、本当に必要な場面だけで導入されているか。単一の `AsyncValue<T>` で十分な画面に不要な state を増やしていないか → `coding.md`
- **DomainModel の UI 整形を行う場合** → Presentation 層の extension に寄っているか、不要な `trim` や値の正規化を混ぜていないか → `coding.md` / `layout.md`
- **中規模以上の画面要素を追加する場合** → `ui/components/` に分割され、page file に抱え込まれていないか → `coding.md` / `layout.md`
- **エラー UI を追加する場合** → ページ全体の失敗表示に `AlertDialogSheet.error` または `ErrorStateView` を用途に応じて使い分けているか → `errors.md`
- **エラー文言を扱う場合** → 例外種別に応じてサーバー文言 / クライアント文言を使い分けているか → `errors.md`
- **新規 Provider を追加する場合** → `riverpod_generator`（`@riverpod` / `@Riverpod(keepAlive: true)`）で生成されているか → `coding.md`
- **`await` を挟んだあとの `BuildContext` を使う場合** → `mounted` ガード済みか → `coding.md`
- **画面遷移を追加する場合** → `TypedGoRoute`（`go_router_builder`）で定義されているか、画面から URL 文字列を直接扱っていないか → `../reference/routing.md`
- **ネットワーク画像を表示する場合** → `cached_network_image` を使っているか → `../reference/packages.md`
- **テストを追加する場合** →
  - `@GenerateNiceMocks` + `ProviderContainer` + `overrides` のパターンに沿っているか → `testing.md`
  - `正常系` / `異常系` の group と日本語の test 名で整理されているか → `testing.md`

## Lint / 自動検査に委譲（AI レビューでは指摘しない）

下記は `analysis_options.yaml` や自動検査で担保する領域のため、review では指摘しない。

- 不変 Widget への `const` 付与
- 長大リストでの `ListView.builder` 選択
- `use_build_context_synchronously` 由来の指摘（必須項目の `mounted` ガードで拾えなかったものは lint が検出する）
- a11y: タップ対象が 48dp 以上か、重要な操作に `Semantics` ラベルが付いているか（design QA 側で扱う）

## レビュー対象外（スコープ除外）

以下は指摘しない:

- 自動生成ファイル（`**/*.g.dart` / `**/*.freezed.dart` / `**/*.mocks.dart` / `lib/data/service/connect/generated/**`）
