# mobile docs

このディレクトリには、mobile 領域の永続的な知識を置きます。
AI エージェントおよび実装者の入口として、まずこのファイルから各規約へ遷移してください。

機能ごとのデザインドックは `design-doc/` 配下に置きます。

## ドキュメント一覧

| ファイル | 概要 |
| --- | --- |
| `architecture.md` | レイヤ責務と依存方向、Presentation/Domain/Data の設計ルール |
| `directory_structure.md` | `lib/` 配下および `test/` の具体的なディレクトリ配置ルール |
| `dart_coding_rule.md` | Dart / Widget / Riverpod / l10n / BuildContext の書き方規約 |
| `error_handling.md` | レイヤ別のエラー処理方針と例外型（骨格） |
| `flutter_review_rule.md` | AI レビュー時の重点観点とチェック項目 |
| `test_conventions.md` | テストの配置・命名・モック・非同期検証の規約 |
| `package_overview.md` | `pubspec.yaml` に含まれる主要パッケージの用途一覧 |
| `task_decomposition.md` | mobile 領域で design doc を実装 task に分解する基本粒度 |
| `design-doc/matchmaking-mvp.md` | マッチメイキング MVP の mobile 観点仕様 |
| `design-doc/profile.md` | プロフィール画面の mobile 観点仕様 |
| `feature_template.md` | 機能ドキュメントの共通テンプレート |
| `DESIGN.md` | デザイン方針とトークン定義 |


## 置くべき内容（ステータス）

| 項目 | ステータス | 配置先 |
| --- | --- | --- |
| ユーザージャーニー | TODO | `docs/` 直下に追加予定 |
| 画面一覧 | TODO | `docs/` 直下に追加予定 |
| ナビゲーションルール | WIP | `directory_structure.md` の `core/routing/` 節 |
| backend API の利用前提 | TODO | `docs/` 直下に追加予定 |
| analytics と観測要件 | TODO（骨格あり） | 下記「analytics と観測」節 |
| 機能別仕様 | 随時 | `design-doc/` 配下 |

## analytics と観測

> ステータス: 骨格のみ。詳細は導入時に別ドキュメント化する。TODO。

- event 命名規約は TBD（snake_case 推奨）
- MVP で最低限計測したい event:
  - アプリ起動
  - ログイン成功 / 失敗
  - マッチ参加
  - マッチ結果表示（成立 / 未成立）
  - チャット開始
- 実装 package / SDK は未定。決定時にこのセクションを差し替える。

## Makefile の主要コマンド

`mobile/Makefile` を正とします。主要な target のみ抜粋:

| target | 用途 |
| --- | --- |
| `make setup` | `mise trust` と Flutter 依存の再導入 |
| `make clean` | toolchain と `flutter pub get` の再実行 |
| `make run ENV=<dev\|staging\|production\|mock>` | `dart-define-from-file` 付きでアプリを起動 |
| `make analyze` | `flutter analyze` を実行 |
| `make test ENV=<dev\|staging\|production\|mock>` | `dart-define-from-file` 付きで `flutter test` を実行 |
| `make verify ENV=<dev\|staging\|production\|mock>` | format check, analyze, test をまとめて実行 |
| `make format-check` | `dart format` の差分チェック（生成物は除外） |
| `make build-runner` | `build_runner` によるコード生成を実行 |

Git hook は repo root の `.githooks/pre-commit` を使います。未設定なら root で `bash scripts/install_git_hooks.sh` を一度実行してください。
