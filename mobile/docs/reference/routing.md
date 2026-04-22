# Routing（go_router）運用

`core/routing/` に集約する画面遷移ルールの詳細。

上位ルールは `../rules/layout.md` の `core/` 節。

## 使用 package

- `go_router` を使う
- ルートは `go_router_builder` の `TypedGoRoute` で定義する

## 定義ルール

- 画面 Widget から URL 文字列を直接組み立てない
- 型付きルートクラス経由で遷移する
- ルート定義は `core/routing/` に集約し、各 `presentation/pages/<page>/` からは参照のみ行う
- 新規画面を追加した際も `core/routing/` へルート定義を追加し、画面側は typed な遷移 API を呼ぶ

## 生成

- `go_router_builder` によるコード生成が必要
- `make build-runner` または `flutter pub run build_runner build --delete-conflicting-outputs` で実行する
