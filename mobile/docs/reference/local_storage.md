# LocalStorage 配置と運用

端末内 key-value 永続化の抽象層・SDK 実装・key ownership の詳細。

上位ルールは `../rules/architecture.md`（Data 層の LocalStorage 節）と `../rules/layout.md`（配置）。

## 抽象と実装の分離

- storage の抽象は `core/local_storage/` に置く
- SDK 依存の実装は `data/service/local_storage/` に置く
- `PreferencesStorage` は設定値やフラグなどの non-sensitive な key-value を扱う
- `SecureStorage` は token や session credential などの sensitive な key-value を扱う

## SDK の閉じ込め

- `SharedPreferences` や `flutter_secure_storage` package を画面や UseCase から直接 import しない
- `SharedPreferences` adapter は薄い read / write に留め、stream と snapshot の責務はその上位の data source に置く
- `SharedPreferences` の stream 化は adapter に混ぜず、同ディレクトリ配下の data source で snapshot と変更通知を扱う

## 配置のまとめ

- non-sensitive な key-value は `PreferencesStorage` として扱い、`SharedPreferences` 実装へつなぐ
- sensitive な key-value は `SecureStorage` として扱い、secure storage 実装へつなぐ
- storage の抽象は `core/local_storage/`、SDK 実装は `data/service/local_storage/`

## 初期化

- `SharedPreferences.getInstance()` のような起動時初期化は `di/prod_overrides.dart` で行う
- `main.dart` は `ProviderScope(overrides: ...)` を組み立てるだけに留める

## 再インストール時の SecureStorage 削除

- iOS の Keychain はアプリをアンインストールしても残るため、`SecureStorage` の login session / token が再インストール後に復元されないようにする
- `shared_preferences` はアンインストールで消えるため、`SecureStorageInstallGuard` が non-sensitive な install id を `PreferencesStorage` に保存する
- 同じ install id を secure storage 側にも保存し、preferences 側だけが消えて secure storage 側の install id が残る状態を再インストールとして扱う
- prod 起動時は `di/prod_overrides.dart` で `SharedPreferences.getInstance()` 後、ProviderScope を組み立てる前に `SecureStorageInstallGuard.ensureInitialized()` を実行する
- legacy install id が両 storage に無い初回導入時は通常アップグレードと区別できないため削除せず、install id を作成して以後の再インストール検出に使う

## key ownership

- feature ごとの key 定義は raw provider に散らさない
- `PreferencesStorage` / `SecureStorage` の key は concern ごとの enum で所有し、文字列を直接 service 実装へ散らさない
- 将来的な concern ごとの store / repository が所有する
- feature が必要とする永続化は、concern ごとの store / repository を介して扱う

## テスト

- `SharedPreferences` を使うテストは `SharedPreferences.setMockInitialValues({})` で初期化する
- secure storage を使うテストでは platform 実装を直接叩かず、`secureStorageProvider` または `flutterSecureStorageProvider` を fake / mock で override する
- local storage の unit test は `test/data/service/local_storage/` 配下に置く
