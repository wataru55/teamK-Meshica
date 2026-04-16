# 追加パッケージ概要

このドキュメントは、`pubspec.yaml` に追加した主要パッケージの用途を簡潔にまとめるためのものです。

## dependencies

| パッケージ | 用途 |
| --- | --- |
| `connectrpc` | Connect プロトコルで型付きの RPC API を呼び出し、バックエンド契約に沿った通信を実装するためのパッケージ。 |
| `flutter_hooks` | Hook ベースで Widget 内の状態やライフサイクルを扱いやすくするためのパッケージ。 |
| `hooks_riverpod` | Riverpod と Flutter Hooks を組み合わせて、状態管理と画面実装をシンプルにするためのパッケージ。 |
| `cached_network_image` | ネットワーク画像をキャッシュ付きで表示し、再表示を高速化するためのパッケージ。 |
| `freezed` | 不変モデルや union/sealed class をコード生成で安全に定義するためのパッケージ。 |
| `freezed_annotation` | `freezed` のコード生成対象をアノテーションで定義するためのパッケージ。 |
| `go_router` | 宣言的に画面遷移とルーティングを管理するためのパッケージ。 |
| `json_annotation` | JSON シリアライズ対象のモデルをアノテーションで定義するためのパッケージ。 |
| `riverpod_annotation` | Riverpod の Provider をアノテーションから生成し、定義を簡潔にするためのパッケージ。 |
| `shared_preferences` | 端末内に軽量な設定値やフラグを保存するためのパッケージ。 |

## dev_dependencies

| パッケージ | 用途 |
| --- | --- |
| `build_runner` | 各種コード生成を実行するためのランナー。 |
| `go_router_builder` | `go_router` のルート定義コードを生成するためのパッケージ。 |
| `flutter_lints` | Flutter / Dart の静的解析ルールを適用するためのパッケージ。 |
| `json_serializable` | JSON のシリアライズ / デシリアライズコードを生成するためのパッケージ。 |
| `mockito` | テスト用の mock オブジェクトを生成して依存を差し替えるためのパッケージ。 |
| `riverpod_generator` | Riverpod の Provider 実装コードを生成するためのパッケージ。 |
