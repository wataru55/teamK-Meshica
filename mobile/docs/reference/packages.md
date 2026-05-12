# 追加パッケージ概要

このドキュメントは、`pubspec.yaml` に追加した主要パッケージの用途を簡潔にまとめるためのものです。
バージョンは `pubspec.yaml` を正とします。本ドキュメントは用途のみを記載します。

## dependencies

| パッケージ | 用途 |
| --- | --- |
| `connectrpc` | Connect プロトコルで型付きの RPC API を呼び出し、バックエンド契約に沿った通信を実装するためのパッケージ。 |
| `dio` | S3 presigned POST へ multipart/form-data で画像 binary を直接アップロードし、送信 progress を取得するための HTTP client。 |
| `fixnum` | proto 生成コードの `uint64` / `int64` フィールドへ Dart の整数値を渡すための `Int64` ランタイム。 |
| `protobuf` | `connectrpc` が扱う Protocol Buffers メッセージのランタイム。生成コードが依存する。 |
| `flutter_hooks` | Hook ベースで Widget 内の状態やライフサイクルを扱いやすくするためのパッケージ。 |
| `flutter_web_auth_2` | Cognito Hosted UI の認可 URL をシステムブラウザで開き、custom scheme callback URL を受け取るためのパッケージ。 |
| `hooks_riverpod` | Riverpod 本体を含み、Flutter Hooks と組み合わせて状態管理と画面実装をシンプルにするためのパッケージ。アプリで直接使う Riverpod エントリはこれ。 |
| `cached_network_image` | ネットワーク画像をキャッシュ付きで表示し、再表示を高速化するためのパッケージ。ネットワーク画像表示の標準手段として使う。 |
| `image_picker` | OS の画像ライブラリ / カメラから upload 候補画像を選択するためのパッケージ。 |
| `image_cropper` | upload 前の用途別 crop UI を提供するためのパッケージ。固定アスペクト比が必要な用途ではオプションで指定する。 |
| `flutter_image_compress` | upload 前画像の EXIF 削除、resize、quality 圧縮を行うためのパッケージ。 |
| `flutter_localizations` | Flutter 標準 UI のローカライズと `MaterialApp` の locale 連携を有効にするための SDK パッケージ。 |
| `freezed` | 不変モデルや union/sealed class をコード生成で安全に定義するためのパッケージ。 |
| `freezed_annotation` | `freezed` のコード生成対象をアノテーションで定義するためのパッケージ。 |
| `geolocator` | 端末の位置情報サービス有効確認、foreground 権限確認・リクエスト、現在位置の one-shot 取得を行うためのパッケージ。 |
| `go_router` | 宣言的に画面遷移とルーティングを管理するためのパッケージ。`TypedGoRoute` を基本にする。 |
| `json_annotation` | JSON シリアライズ対象のモデルをアノテーションで定義するためのパッケージ。 |
| `mobile_scanner` | アプリ内カメラでバディ招待 QR の raw 6 文字 uppercase hex code を読み取るためのパッケージ。 |
| `slang` | JSON などから型安全な翻訳コードを生成し、アプリ全体の L10n 基盤を構築するためのパッケージ。 |
| `slang_flutter` | `slang` を Flutter の `BuildContext` や `TranslationProvider` と連携して使うための補助パッケージ。 |
| `riverpod_annotation` | Riverpod の Provider をアノテーションから生成し、定義を簡潔にするためのパッケージ。 |
| `shared_preferences` | 端末内に軽量な設定値やフラグを保存するためのパッケージ。 |
| `flutter_secure_storage` | token や session credential などの機密値を OS の安全な保存領域に保持するためのパッケージ。 |
| `oauth2` | Cognito Authorization Code Flow + PKCE の query parameter 生成、callback `state` 検証、token exchange を扱うためのパッケージ。 |
| `url_launcher` | チャット本文などに含まれる URL を外部ブラウザまたは対応アプリで開くためのパッケージ。 |
| `pretty_qr_code` | バディ招待コードを raw 6 文字 uppercase hex payload の QR として描画するためのパッケージ。 |
| `rive` | Rive で作成した `.riv` アニメーション asset を Flutter 画面上で再生するためのパッケージ。 |

## dev_dependencies

| パッケージ | 用途 |
| --- | --- |
| `build_runner` | 各種コード生成を実行するためのランナー。 |
| `go_router_builder` | `go_router` のルート定義コードを生成するためのパッケージ。`TypedGoRoute` 運用に必須。 |
| `flutter_lints` | Flutter / Dart の静的解析ルールを適用するためのパッケージ。 |
| `json_serializable` | JSON のシリアライズ / デシリアライズコードを生成するためのパッケージ。 |
| `mockito` | テスト用の mock オブジェクトを生成して依存を差し替えるためのパッケージ。 |
| `riverpod_generator` | Riverpod の Provider 実装コードを生成するためのパッケージ。 |
