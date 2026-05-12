# mobile TestFlight release CD

## 背景

release ブランチへ mobile 変更が merge されたら、iOS の production build を署名付き IPA として作成し、TestFlight へアップロードして tester 配布まで進めたい。

GitHub Actions では merge commit が `release` ブランチへ push されるため、配布 workflow は `push` / `branches: [release]` を入口にする。

## 対象範囲

- `.github/workflows/` に TestFlight 配布 workflow を追加する
- `mobile/` に Fastlane 設定を追加する
- workflow 内で CI の署名情報から `ExportOptions.plist` を動的生成する
- `mobile/README.md` に運用メモを追加する

## 非対象

- App Store 本番リリース
- Android 配布
- Apple Developer Portal での証明書 / provisioning profile 作成
- GitHub repository / environment secrets の実登録
- TestFlight の tester / group 管理

## 方針

1. `release` ブランチへの push を契機に `Mobile TestFlight CD` workflow を起動する。
2. 既存の Flutter format / analyze / test を通してから配布 job へ進む。
3. `mobile/dart_defines/production.json` を使って Flutter iOS release build を作成する。
4. GitHub Secrets に入れた Apple Distribution certificate と App Store provisioning profile を CI 上の一時 keychain / Xcode provisioning profiles directory に復元する。
5. 復元した provisioning profile の UUID / team ID から `ExportOptions.plist` を `RUNNER_TEMP` 配下に生成する。
6. Fastlane `upload_to_testflight` を App Store Connect API key 認証で実行する。
7. `TESTFLIGHT_EXTERNAL_GROUPS` が空なら internal tester 向け、値があれば external tester group 向けに配布する。

## 必要な GitHub Secrets / Variables

Secrets:

- `IOS_DISTRIBUTION_CERTIFICATE_BASE64`: Apple Distribution certificate の `.p12` を base64 化した値
- `IOS_DISTRIBUTION_CERTIFICATE_PASSWORD`: `.p12` のパスワード
- `IOS_PROVISIONING_PROFILE_BASE64`: App Store 用 `.mobileprovision` を base64 化した値
- `IOS_KEYCHAIN_PASSWORD`: CI 一時 keychain の任意パスワード
- `APP_STORE_CONNECT_API_KEY_ID`: App Store Connect API key の Key ID
- `APP_STORE_CONNECT_ISSUER_ID`: App Store Connect API key の Issuer ID
- `APP_STORE_CONNECT_API_KEY_CONTENT_BASE64`: `AuthKey_XXXXXXXXXX.p8` の中身を base64 化した値

App Store Connect API key は TestFlight build 情報や tester 配布を更新できる権限で作成する。目安は App Manager 以上。

Variables:

- `TESTFLIGHT_EXTERNAL_GROUPS`: 外部 tester group に配布する場合のみ、group 名を comma-separated で指定する
- `TESTFLIGHT_NOTIFY_EXTERNAL_TESTERS`: 外部 tester へ通知する場合は `true`

## 検証観点

- workflow が `release` への push でのみ自動起動し、手動 `workflow_dispatch` でも起動できる
- mobile / proto public / 配布 workflow 変更があったときだけ自動起動する
- 配布前に既存 Flutter check が成功している
- Fastlane lane が build number と dart-define file を CI から受け取れる
- workflow に secret の直書きがない
- IPA export method が App Store / TestFlight アップロード向けになっている

## 進捗メモ

- 2026-05-09: 既存 CI は pull_request 前提で、release branch への push CD は未整備であることを確認した。
- 2026-05-09: TestFlight 配布 workflow、Fastlane lane、運用 README を追加する方針にした。
