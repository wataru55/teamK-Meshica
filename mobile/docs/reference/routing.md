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
- メインタブの下タブを前面に出さない全画面導線は、`StatefulShellRoute` 配下へ入れず top-level route として定義する

## 外部リンク / QR からの起動

- 外部カメラアプリやブラウザからアプリへ戻す導線は、原則として Universal Links / Android App Links 用の HTTPS URL を使う
- custom scheme は dev / staging / OAuth callback など限定用途に留め、本番 QR の正規 payload にはしない
- iOS では Associated Domains に `applinks:<domain>` を追加し、対象ドメインで `apple-app-site-association` を配信する
- Android では `android:autoVerify="true"` の intent filter を追加し、対象ドメインで `/.well-known/assetlinks.json` を配信する
- app link で受ける path は `TypedGoRoute` で定義し、query parameter を route class の引数として受け取る
- app 未インストール時は同じ HTTPS URL が Web fallback page として開くため、必要に応じてストア誘導やコード表示を Web 側で用意する
- buddy invite QR の MVP 正規 payload は app link ではなく raw 6 文字 uppercase hex code とする。標準カメラ / 外部 QR reader からアプリへ自動復帰できないため、app 内 scanner または手入力を正規導線にする
- 将来 buddy invite を app link 化する場合は `https://link.<official-domain>/buddy-invite?code=<code>` を payload にし、mobile route では `/buddy-invite` の `code` query を `CreateBuddyByInviteCode` 用に正規化する
- App Links / Universal Links 用の production host を用意する場合は、通常の Web / API host と分けた `link.<official-domain>` を推奨する

## 生成

- `go_router_builder` によるコード生成が必要
- `make build-runner` または `flutter pub run build_runner build --delete-conflicting-outputs` で実行する
