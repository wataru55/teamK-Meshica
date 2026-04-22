# Makefile の主要コマンド

`mobile/Makefile` を正とする。主要な target のみ抜粋。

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

## Git hook

repo root の `.githooks/pre-commit` を使う。
未設定なら root で `bash scripts/install_git_hooks.sh` を一度実行する。
