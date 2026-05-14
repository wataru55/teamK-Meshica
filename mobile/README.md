# mobile

`Meshica` の Flutter mobile アプリです。日常的な開発コマンドは `mobile/Makefile` を入口にします。

## セットアップ

```bash
make setup
```

repo root の git hook を使う場合は、一度だけ root で次を実行します。

```bash
bash scripts/install_git_hooks.sh
```

## よく使うコマンド

```bash
make run ENV=dev
make analyze
make test ENV=dev
make verify ENV=dev
make build-runner
```

## TestFlight 配布

mobile 変更を含む PR が `release` ブランチへ merge されると、`.github/workflows/mobile-testflight.yaml` が production dart-define で署名付き IPA を作成し、Fastlane で TestFlight にアップロードします。

App Store Connect upload は iOS 26 SDK 以降でビルドされた IPA を要求するため、配布 job は GitHub Actions の `macos-26` runner に固定しています。`macos-latest` は移行期間中に古い macOS / Xcode を指すことがあるため、TestFlight 配布 workflow では使いません。

GitHub Actions の `testflight` environment に次の Secrets を登録します。

- `IOS_DISTRIBUTION_CERTIFICATE_BASE64`
- `IOS_DISTRIBUTION_CERTIFICATE_PASSWORD`
- `IOS_PROVISIONING_PROFILE_BASE64`
- `IOS_KEYCHAIN_PASSWORD`
- `APP_STORE_CONNECT_API_KEY_ID`
- `APP_STORE_CONNECT_ISSUER_ID`
- `APP_STORE_CONNECT_API_KEY_CONTENT_BASE64`

App Store Connect API key は、TestFlight の build 情報や tester 配布を更新できるように App Manager 以上の権限で作成します。

`.p12`、`.mobileprovision`、`.p8` は macOS なら次のように base64 化できます。

```bash
base64 -i path/to/file | pbcopy
```

デフォルトでは internal tester 向け配布として扱います。手動実行で外部 tester group にも配布する場合は、`external_groups` に group 名を comma-separated で入れます。外部 tester へ通知する場合は `notify_external_testers=true` も選択します。

## 関連ドキュメント

- `AGENTS.md`
- `ARCHITECTURE.md`
- `docs/README.md`
