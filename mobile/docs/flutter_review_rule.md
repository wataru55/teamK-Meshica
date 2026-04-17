# Flutter / dart コードレビュー規約

AI エージェントがプルリクエストをレビューする際の flutter に関するルール。

## 重点観点

1. **バグの起こりにくい設計か** — 境界条件、null 安全、非同期処理の競合、例外経路
2. **可読性・命名** — 意図の伝わる命名、責務の単一性、過度なネストや暗黙の依存がないか
3. **アーキテクチャに準拠しているか** — `architecture.md` に定義されたレイヤ・依存方向に沿っているか
4. **Lint 準拠** — `analysis_options.yaml`（`flutter_lints` 標準 + 将来の追加ルール）に従っているか
5. **既存ルールへの準拠** — 下記「特にチェックすべき実装ルール」を参照

## 特にチェックすべき実装ルール

既存ルールへの違反は必ず指摘する。詳細は各ルールファイルを参照。

- ウィジェットが関数ではなく **クラス** で定義されているか → `dart_coding_rule.md`
- `StatefulWidget` を使っていないか（`StatelessWidget` / `ConsumerWidget` / `HookConsumerWidget` / `HookWidget` のいずれかを使用）→ `dart_coding_rule.md`
- `on` 句のない `catch` で例外を握り潰していないか → `dart_coding_rule.md` / `error_handling.md`
- Repository レイヤーの外に生の例外が漏れていないか → `error_handling.md`
- ユーザーに見える文字列がハードコーディングされていないか、l10n で管理されているか → `dart_coding_rule.md`
- Provider が `riverpod_generator`（`@riverpod` / `@Riverpod(keepAlive: true)`）で生成されているか → `dart_coding_rule.md`
- 一過性アクション用の Provider が `hogehogeActionProvider` 命名規約に従い、UI 側で `ref.handleAsyncValue` を通してハンドリングされているか → `dart_coding_rule.md`
- `await` を挟んだあとの `BuildContext` 使用が `mounted` ガード済みか（`use_build_context_synchronously`）→ `dart_coding_rule.md`
- go_router のルートは `TypedGoRoute`（`go_router_builder`）で定義されているか、画面から URL 文字列を直接扱っていないか → `directory_structure.md`
- 画面内で閉じない画像はネットワーク表示時に `cached_network_image` を使っているか → `package_overview.md`
- a11y: タップ対象が 48dp 以上か、重要な操作に `Semantics` ラベルが付いているか
- パフォーマンス: 不変 Widget に `const` が付いているか、長大リストで `ListView.builder` を使っているか
- テストが `@GenerateNiceMocks` + `ProviderContainer` + `overrides` のパターンに沿っているか → `test_conventions.md`

## レビュー対象外（スコープ除外）

以下は指摘しない:

- 自動生成ファイル（`**/*.g.dart` / `**/*.freezed.dart` / `**/*.mocks.dart` / `lib/data/service/connect/generated/**`）
