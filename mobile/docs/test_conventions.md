# テスト規約

テストを作成するときに参照します。

## テスト方針

- 正常系と異常系をそれぞれの状況でテストする。
  - 引数や依存など想定しうるパターンを網羅する。
- Widget / Controller / UseCase は Repository を mock 化して検証する。
- Repository impl は ApiService を mock 化して検証する。
- カバレッジの目標値は設けない（MVP 方針）。重要経路の網羅を優先する。

## ディレクトリ構造

`test/` 配下は `directory_structure.md` のレイヤー構造に対応させる。

```text
test/
  presentation/
    pages/
      <page>/
        state/
          <page>_page_controller_test.dart
  domain/
    usecase/
      <usecase>_test.dart
  data/
    repository_impl/
      <repository>_impl_test.dart
```

- integration テストを切る場合は `test/integration/` を別途設ける。
- `test/` 直下の helper（`change_listener.dart` など）は共通利用する。

## 命名規約

- テストファイル名は `<target>_test.dart` とする。
- ひとつの対象クラスにつき 1 ファイルを基本とする。
- 画面テストは対象 Widget に揃えて `<widget>_test.dart` とする。

## モック生成

- モックは **mockito** の `@GenerateNiceMocks` で生成する。
- テストファイルの冒頭に対象の Repository / Usecase を列挙し、自動生成された `*.mocks.dart` を import する。

```dart
@GenerateNiceMocks([
  MockSpec<AuthRepository>(),
  MockSpec<AccountRepository>(),
])
void main() { ... }
```

- モック生成は `make build-runner` または `flutter pub run build_runner build --delete-conflicting-outputs` で実行する。

## ProviderContainer による DI オーバーライド

- Riverpod のテストでは `ProviderContainer` を用い、`overrides` でモックを差し込む。
- `setUp` 内で `ProviderContainer` を生成し、`reset(mock)` を呼ぶ。`tearDown` で `container.dispose()` する。
- local storage を使うテストも、SDK を直接初期化するより Provider override を優先する。

```dart
late ProviderContainer ref;
final mockRepo = MockAuthRepository();

setUp(() {
  reset(mockRepo);
  ref = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(mockRepo),
    ],
  );
});

tearDown(() => ref.dispose());
```

## 非同期状態の検証

- `ref.listen` で `AsyncValue` の遷移を観測する場合は `ChangeListener` ヘルパー（`test/change_listener.dart`）を使用する。
  - ステータス: ヘルパーは未整備（TODO）。導入時にこのパスに配置する。
- Mockito の `verify` でコールバック呼び出しを検証する際は `MockChangeListener` を `reset()` してから使うこと。

## Widget テストの指針

- 状態遷移（loading / empty / error / success）ごとに最低 1 ケースを用意する。
- `tester.pump()` と `tester.pumpAndSettle()` は使い分ける:
  - 特定フレーム後の状態を見る場合は `pump(Duration)`
  - 全アニメーション完了後を見る場合は `pumpAndSettle`（ただし無限アニメーションに注意）
- golden test は MVP では採用しない。必要性が出た段階で導入を検討する。

## その他

- `TestWidgetsFlutterBinding.ensureInitialized()` が必要なテストでは `setUp` の先頭で呼び出す。
- `SharedPreferences` を使うテストは `SharedPreferences.setMockInitialValues({})` で初期化する。
- secure storage を使うテストでは platform 実装を直接叩かず、`secureStorageProvider` または `flutterSecureStorageProvider` を fake / mock で override する。
- local storage の unit test は `test/data/service/local_storage/` 配下に置く。
