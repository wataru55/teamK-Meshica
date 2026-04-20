# 2026-04-17 Mobile Error Handling

## 目的

`mobile/` で API 由来の失敗をアプリ内共通例外へ統一し、`connectrpc` 依存の例外を Repository 境界で吸収する。

## 今回の対応

- `mobile/lib/core/exception/app_exception.dart` に共通例外を追加
- `mobile/lib/data/repository_impl/repository_exception_mapper.dart` に `Exception -> AppException` 変換を追加
- `connect.ConnectException` を `Code` ごとに `AppException` サブクラスへ変換
- `mobile/test/data/repository_impl/repository_exception_mapper_test.dart` で変換ロジックを検証
- `mobile/docs/error_handling.md` に Repository 境界の方針とマッピング表を追記

## 現在の状態

- Repository 境界で使う共通例外基盤は実装済み
- `connectrpc` の生例外を Domain / Presentation に漏らさない土台はできた
- concrete repository 実装はまだ無いため、各 Repository への適用は今後実施する

## 後回しにすること

- 画面側のエラーハンドリング共通化
- `WidgetRefEx.handleAsyncValue` の実装
- `AppException` から UI 表示文言・表示形式への変換
- 画面共通の error view / dialog / snackbar ルールの実装

## 次にやるとよいこと

1. concrete repository 実装に `mapRepositoryException` を適用する
2. Presentation 層で `AsyncValue.error` と `ActionProvider` の扱いを共通化する
3. `AppException` ごとの UI 文言と retry 方針を定義する
