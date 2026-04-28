# 実行計画: mobile Flutter コード規約調整（#215）

## 目的

`#215` の指摘をもとに、mobile 領域の Flutter / Dart 規約を実装現場に沿って整理する。
本タスクは **docs のみ**が対象。コードや analyzer 設定は変更しない。

以下の 2 段階で進める:

1. `#215` の 15 要求に対応するルール内容の整備（段階 A）
2. 常時投入コンテキスト量の最適化を目的とした、mobile docs 構造の再編（段階 B）

段階 A の内容は段階 B で `rules/` 配下へ単一正本化して吸収する。

## 対象範囲

- `mobile/docs/` 配下すべて
- `mobile/AGENTS.md`, `mobile/ARCHITECTURE.md`（入口導線）
- `mobile/src/README.md`（配置リンク）
- `.claude/`, `.codex/`, `.rulesync/` の code review rule 参照
- `mobile/docs/design-doc/` 配下の相互参照
- 関連する過去 exec-plan の旧パス参照

## 背景

- private helper や private widget の切り出しが過剰で、かえって読みづらくなる場面がある
- page と component の責務境界、state モデルを作る基準、`freezed` の適用基準が曖昧
- UI 表示用 extension、`AsyncValue.when`、エラー文言、エラーダイアログ、テスト命名の運用が docs で十分に定義されていない
- 現行 docs は大枠のレイヤ責務は定義済みだが、`#215` で求められた実装粒度の指針が不足している
- `#215` 反映後の docs は量が増え、同じルールが複数ファイルへ重複記載されていた。AI が実装タスクで常時ロードする量として過密になりつつあり、ルールが曖昧化する懸念があった

## 決定事項（段階 A）

- Widget を返す関数は原則禁止とし、`@Preview` 用のエントリ関数だけを例外として許容する（`widget_previews` 機構の技術的制約）
- ファイルルートで禁止するのは mutable な状態変数や画面専用の作業変数とし、`Provider` や immutable な定数は許容する
- エラー文言はケース別に扱う
  - `ValidationException` / `DomainException` / `NotFoundException` はサーバー文言を第一候補にする
  - `NetworkException` / `AuthException` / `PermissionException` / `RequestCanceledException` / `UnknownDomainException` はクライアント既定文言を優先する
- エラーダイアログの標準 API は既存実装に合わせて `AlertDialogSheet.error` とする
- state モデルは複数変数をまとめて扱う場合にのみ作り、`AsyncValue<T>` や単一値で足りる場合は作らない
- 画面描画は `AsyncValue.when`、押下起点の一過性アクションは `<動詞>ActionProvider` + `handleAsyncValue` と使い分ける
- 表示専用の UI 整形は Presentation 層 extension で行い、不要な `trim` を増やさない
- イミュータブルなモデルは基本 `freezed` を使う
- テストは `正常系` / `異常系` の group で整理し、test 名は日本語で書く
- mock は `@GenerateNiceMocks` を使い、手書き mock を新規に増やさない

## 決定事項（段階 B）

- mobile docs を次の 3 区分に再編する
  - `mobile/docs/rules/`: 実装タスクで毎回ロードされる規約の単一正本
  - `mobile/docs/reference/`: タスクに応じて必要な時だけ読む詳細情報
  - `mobile/docs/design-doc/`: 機能ごとの画面仕様（既存位置を維持）
- 旧 docs 6 本（`dart_coding_rule.md` / `architecture.md` / `directory_structure.md` / `error_handling.md` / `test_conventions.md` / `flutter_review_rule.md`）は**完全削除**する
- 旧 4 docs（`package_overview.md` / `feature_template.md` / `task_decomposition.md` / `DESIGN.md`）は `reference/` 配下へ**移設**する
- 同一ルールの多重記述を排除し、正本 1 ファイル + 他ファイルからは参照リンクのみに整理する
- `review.md` を **必須 / 条件付き / lint 委譲** の 3 階層構造に再編する
- `mobile/docs/rules/` 各ファイルの行数上限は設けない（内容優先）

## 実施ステップ

### 段階 A（#215 の要求を既存 docs に反映。完了済みで段階 B に吸収済み）

1. `dart_coding_rule.md` に `#215` の粒度ルールを追加した
2. `architecture.md` と `directory_structure.md` に page / component / state / extension の責務境界を反映した
3. `error_handling.md` にサーバー文言とクライアント文言の使い分け、およびエラー UI の標準を追記した
4. `test_conventions.md` と `flutter_review_rule.md` にテスト命名・group・review 観点を反映した
5. `README.md` を更新して索引説明を最新化した

### 段階 B（Phase 単位で 5 commit）

- **Phase 1:** `rules/` 配下に 6 本を新規作成（coding / architecture / layout / errors / testing / review）。旧 docs は併存のまま。
- **Phase 2:** `reference/` 配下に詳細ドキュメント 7 本を新規作成し、既存 4 本（packages / feature_template / task_decomposition / DESIGN）を移設。移設ファイル内のリンクを新パスに合わせて更新。
- **Phase 3:** `mobile/docs/README.md` を新構造入口へ全面書き換え、`mobile/AGENTS.md` / `mobile/ARCHITECTURE.md` / `mobile/src/README.md` / `.claude` `.codex` `.rulesync` / `mobile/docs/design-doc/` / 関連 exec-plan の旧パス参照を一括差し替え。
- **Phase 4:** 旧 docs 6 本を `git rm` で完全削除。
- **Phase 5:** 本 exec-plan を新構造に合わせて全面書き換え、`#215` 要求と正本ファイルの対応表を末尾に追加、検証結果を記録。

## 検証観点と結果

| 観点 | 結果 |
| --- | --- |
| 旧パス参照が repo 全体からゼロ（本 exec-plan を除く） | ✅ `rg` で 0 件を確認 |
| `#215` の 15 要求がすべて `rules/` 配下で正本化 | ✅ 下記対応表を参照 |
| `rules/` に重複した多重記述が無い | ✅ 正本化マッピングに従い一箇所集約 |
| `review.md` が必須 / 条件付き / lint 委譲の 3 階層 | ✅ 3 階層構造で再編 |
| `mobile/AGENTS.md` だけを起点に rules/ に辿れる | ✅ 「まず読むもの」「タスク別の追加参照」に新パスを明記 |
| docs 変更だけで完結し、コードファイルへ変更が及んでいない | ✅ `lib/` および `analysis_options.yaml` は非変更 |

### コンテキスト量の変化

- 旧構成（rules 相当 7 本）: 約 54.3 KB / 1,019 行
- 新 `rules/` 6 本: 約 42.4 KB / 826 行
- 削減率: **約 22%**（行数ベースでは約 19%）
- `reference/` 11 本（30.0 KB）は常時ロード対象外。タスク時の追加投入に移行

## #215 要求 → 正本ファイル対応表

| # | #215 の要求 | 正本ファイル | 備考 |
| --- | --- | --- | --- |
| 1 | プライベート変数 / 関数の使い加減。使いすぎて逆にわかりにくい | `mobile/docs/rules/coding.md` | 「複数回使う、責務境界、`build` の可読性」を基準に明記。過剰な切り出しを避ける指針も記載 |
| 2 | widget の分割方針。page は基本 1 クラス、大きな括りは component 化 | `mobile/docs/rules/coding.md` / `mobile/docs/rules/layout.md` | coding.md に判断軸、layout.md に配置ルール。page / ui/components / private widget の境界を定義 |
| 3 | イミュータブルなモデルは基本 `freezed` 使え | `mobile/docs/rules/coding.md` | DomainModel / PageState / 入力モデル / 結果モデルを対象に明記 |
| 4 | UI 用に DomainModel を弄るときは extension。余計な `trim` はいらない | `mobile/docs/rules/coding.md` / `mobile/docs/rules/layout.md` | 表示整形は Presentation 層 extension、`trim` は意味のある場面に限定 |
| 5 | ファイルのルートに変数置くな | `mobile/docs/rules/coding.md` | 許容対象（`Provider` / const / final / 生成コード / `@Preview` 補助）も明記 |
| 6 | エラー文言は基本サーバー | `mobile/docs/rules/errors.md` | 基本方針と例外種別ごとの分岐を文言優先順位表として具体化 |
| 7 | 画面は基本コンポーネント分割・ファイル分離 | `mobile/docs/rules/layout.md` | 単一 page 内の中規模以上の UI は `ui/components/` へ分離 |
| 8 | コメントは日本語で書け | `mobile/docs/rules/coding.md` | dartdoc と inline の両方で日本語を明記 |
| 9 | エラーポップアップは `AlertDialog.error` 使え | `mobile/docs/rules/errors.md` | 現行コードの命名に合わせて `AlertDialogSheet.error` を標準とする |
| 10 | テストの項目は正常系・異常系で group | `mobile/docs/rules/testing.md` | サンプルコードつきで必須化 |
| 11 | テスト項目は日本語 | `mobile/docs/rules/testing.md` | group / test 名ともに日本語 |
| 12 | state モデルは複数変数のときだけ。不要なら直接 state として使え | `mobile/docs/rules/coding.md` | `AsyncValue<T>` や単一 primitive / enum で足りる場合は state を作らない |
| 13 | `AsyncValue` のときは `AsyncValue.when` で出し分け | `mobile/docs/rules/coding.md` | 一過性アクションとの使い分け（`handleAsyncValue` は `reference/riverpod_action_provider.md`）も明記 |
| 14 | widget 関数は何があっても使うな | `mobile/docs/rules/coding.md` | `@Preview` のみ例外。`widget_previews` 機構の技術的制約という根拠も記載 |
| 15 | テスト mock は mockito (`@GenerateNiceMocks`) | `mobile/docs/rules/testing.md` | 手書き mock を増やさない明示も含む |

## 補助参照（reference/）

上記ルールの詳細や実装運用は以下の reference/ に退避済み。

- `mobile/docs/reference/riverpod_action_provider.md`: `<動詞>ActionProvider` 命名と `handleAsyncValue`
- `mobile/docs/reference/exception_types.md`: `AppException` サブクラスと Connect code 対応表
- `mobile/docs/reference/local_storage.md`: LocalStorage 配置と key ownership
- `mobile/docs/reference/di_provider_layout.md`: DI / Provider の詳細配置
- `mobile/docs/reference/routing.md`: go_router / TypedGoRoute 運用
- `mobile/docs/reference/analytics.md`: analytics の骨格
- `mobile/docs/reference/makefile.md`: Makefile 主要 target
- `mobile/docs/reference/packages.md`: パッケージ一覧
- `mobile/docs/reference/feature_template.md`: 機能 docs テンプレート
- `mobile/docs/reference/task_decomposition.md`: タスク分解粒度
- `mobile/docs/reference/DESIGN.md`: デザイントークン
