# mobile docs

このディレクトリには、mobile 領域の永続的な知識を置きます。
AI エージェントおよび実装者の入口として、まずこのファイルから各規約へ遷移してください。

機能ごとのデザインドックは `design-doc/` 配下に置きます。

## 使い方の基本方針

- **rules/**: Flutter 実装タスクやレビューのたびに**必ず**読む実装規約。薄く単一正本に保つ。
- **reference/**: タスクに応じて**必要な時だけ**参照する詳細情報。毎回はロードしない。
- **design-doc/**: 機能ごとの画面仕様。該当機能に触れるときのみ参照する。

## 毎回読むもの（rules/）

| ファイル | 用途 |
| --- | --- |
| `rules/coding.md` | Dart / Widget / Riverpod / `freezed` / `AsyncValue.when` / private helper / コメント / l10n / catch 句 の書き方 |
| `rules/architecture.md` | Presentation / Domain / Data の層責務と依存方向 |
| `rules/layout.md` | `lib/` 配下のディレクトリ配置、`pages/<page>/` 構成、extension 配置 |
| `rules/errors.md` | レイヤ別エラー責務、サーバー文言とクライアント文言の使い分け、`AlertDialogSheet.error` / `ErrorStateView` の使い分け |
| `rules/testing.md` | テスト配置、`正常系` / `異常系` group、`@GenerateNiceMocks` |
| `rules/review.md` | PR レビューの必須 / 条件付き / lint 委譲 の 3 階層チェックリスト |

## 必要時に参照するもの（reference/）

| ファイル | 用途 |
| --- | --- |
| `reference/riverpod_action_provider.md` | `<動詞>ActionProvider` 命名と `handleAsyncValue` ハンドリング |
| `reference/exception_types.md` | `AppException` サブクラス一覧と Connect code 対応表 |
| `reference/local_storage.md` | LocalStorage の抽象・SDK 実装・key ownership |
| `reference/di_provider_layout.md` | DI / Provider の詳細配置と override 結線 |
| `reference/routing.md` | `go_router` / `TypedGoRoute` 運用 |
| `reference/analytics.md` | analytics の骨格（未確定） |
| `reference/makefile.md` | `mobile/Makefile` の主要 target 抜粋 |
| `reference/packages.md` | `pubspec.yaml` の主要パッケージの用途一覧 |
| `reference/feature_template.md` | 機能ドキュメントの共通テンプレート |
| `reference/task_decomposition.md` | design doc を mobile 実装 task に分解する粒度 |
| `reference/DESIGN.md` | デザイン方針とカラートークン定義 |

## 機能ごとの design doc

| ファイル | 用途 |
| --- | --- |
| `design-doc/home.md` | ホーム画面の mobile 観点仕様 |
| `design-doc/buddy.md` | バディ機能の mobile 観点仕様 |
| `design-doc/matchmaking-mvp.md` | マッチメイキング MVP の mobile 観点仕様 |
| `design-doc/chat.md` | チャット画面の mobile 観点仕様 |
| `design-doc/history.md` | 履歴画面の mobile 観点仕様 |
| `design-doc/profile.md` | プロフィール画面の mobile 観点仕様 |
| `design-doc/profile-image-upload.md` | プロフィール画像アップロードの mobile 観点仕様 |
| `design-doc/login.md` | ログイン画面の mobile 観点仕様 |
| `design-doc/logout.md` | ログアウト処理の mobile 観点仕様 |
| `design-doc/location.md` | 任意タイミングで現在地を取得する mobile 基盤仕様 |
| `design-doc/image-upload-base.md` | S3 直接画像アップロードの mobile 基盤仕様 |
| `design-doc/developer-screen.md` | 開発者画面の mobile 観点仕様 |
| `design-doc/place-recommend.md` | チャット画面のお店レコメンド機能の mobile 観点仕様 |
| `design-doc/topic-recommend.md` | チャット画面の話題レコメンド機能の mobile 観点仕様 |

## まず見る場所

- 領域ルールと編集境界: `../AGENTS.md`
- レイヤ責務: `rules/architecture.md`
- 実装配置: `rules/layout.md`
- 書き方: `rules/coding.md`
- エラー: `rules/errors.md`
- テスト: `rules/testing.md`
- レビュー観点: `rules/review.md`
- UI デザイン: `reference/DESIGN.md`
- 機能ごとの画面状態、ユーザージャーニー、backend 依存: `design-doc/` 配下

## feature doc の最低ライン

`reference/feature_template.md` を使う feature doc には、少なくとも次を含める。

- `6. 画面一覧`
- `7. ユーザージャーニー`
- `8. 画面・状態`
- `10. backend への依存`
- `12. テスト観点`

特定画面に紐付かない基盤 doc（例: `design-doc/location.md`、`design-doc/image-upload-base.md`）はこの最低ラインの例外として扱い、`画面一覧` / `ユーザージャーニー` / `画面・状態` の代わりに、共通の取得シーケンスや結果状態の分類など、画面非依存の境界定義を残す。

feature ごとの docs に分散記載している内容を、未整備のまま `docs/` 直下へ重複追加しない。
横断的な共通知識としてまとまった時点でのみ、新規の shared doc を追加する。

## 置くべき内容（ステータス）

| 項目 | ステータス | 配置先 |
| --- | --- | --- |
| 画面一覧 | WIP | `design-doc/profile.md`、`design-doc/profile-image-upload.md`（Draft）、`design-doc/chat.md`、`design-doc/history.md`、`design-doc/home.md`（Draft）、`design-doc/buddy.md`（Draft）、`design-doc/login.md`、`design-doc/logout.md`、`design-doc/matchmaking-mvp.md`、`design-doc/developer-screen.md`、`design-doc/place-recommend.md`（Draft）、`design-doc/topic-recommend.md`（Draft） |
| ユーザージャーニー | WIP | `design-doc/profile.md`、`design-doc/profile-image-upload.md`（Draft）、`design-doc/chat.md`、`design-doc/history.md`、`design-doc/home.md`（Draft）、`design-doc/buddy.md`（Draft）、`design-doc/login.md`、`design-doc/logout.md`、`design-doc/matchmaking-mvp.md`、`design-doc/developer-screen.md`、`design-doc/place-recommend.md`（Draft）、`design-doc/topic-recommend.md`（Draft） |
| ナビゲーションルール | WIP | `reference/routing.md` |
| backend API の利用前提 | WIP | `design-doc/` 配下の `backend への依存` 節、および `rules/architecture.md` の Data / Repository 境界。現在地取得は backend API 非依存として `design-doc/location.md` に記載。S3 直接画像アップロードの backend 依存は `design-doc/image-upload-base.md`、プロフィール avatar 用の結線は `design-doc/profile-image-upload.md` に記載。お店レコメンドの backend 依存は `design-doc/place-recommend.md`、話題レコメンドの backend 依存は `design-doc/topic-recommend.md` に記載 |
| analytics と観測要件 | TODO | `reference/analytics.md`。各 feature doc では必要 event / observable state を個別に明記する |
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
| `make l10n` | `slang` による翻訳コード生成を実行 |
| `make format-check` | `dart format` の差分チェック（生成物は除外） |
| `make build-runner` | `slang` と `build_runner` によるコード生成を実行 |

Git hook は repo root の `.githooks/pre-commit` を使います。未設定なら root で `bash scripts/install_git_hooks.sh` を一度実行してください。
