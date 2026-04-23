# DI / Provider 配置詳細

Riverpod Provider 定義と override 結線の配置ルール。

上位ルールは `../rules/architecture.md` の DI 節と `../rules/layout.md` の `di/` 節。

## composition root

- `di/` は Provider override を使った実装結線を集約する composition root として扱う
- レイヤそのものではなく、アプリ起動時の結線責務に限定する

主な配置先:

- `provider_overrides.dart`: 現在のビルドで使う override 一覧の入口
- `prod_overrides.dart`: 本番実装を結線する override
- `mock_overrides.dart`: モックビルド用の override

補足:

- `main.dart` は `ProviderScope(overrides: ...)` を組み立てるだけに留める
- Provider の定義自体は `data` `domain` `presentation` の責務に近い場所へ置く

## Provider 定義の配置

- `data/service/providers.dart`: ApiService などの Provider を置く
  - ApiService 抽象ごとの Provider を集約し、**1 抽象につき 1 Provider** だけ置く
  - Connect / Protobuf の生成クライアントを使う具象実装（例: `ConnectProfileApiService`）に対して**専用 Provider を作らない**。具象の生成は `data/service/providers.dart` の Provider 内で直接行い、`connectUnaryTransportProvider` / `connectStreamingTransportProvider` など必要な依存はその内部で `ref.watch` する。Unary RPC 主体の ApiService は `connectUnaryTransportProvider`、server streaming RPC を含む ApiService は `connectStreamingTransportProvider` を watch する
  - 例: `profileApiServiceProvider` が `ConnectProfileApiService(UserServiceClient(transport))` を直接 return する（`lib/data/service/providers.dart`）
  - Provider 名は抽象名ベースで `xxxApiServiceProvider` と命名し、`connectXxxApiServiceProvider` のような実装名ベースの Provider は作らない
  - mock / fake への差し替えは、ApiService 抽象の Provider を `di/` から override して行う
- `data/service/local_storage/`: storage SDK とその adapter / Provider を置く（詳細は `local_storage.md`）
- `domain/repository_interface/providers.dart`: Repository 抽象の Provider を置く
- `domain/usecase/providers.dart`: UseCase の Provider を置く
- 画面専用の Controller Provider は `presentation/pages/<page>/state/<page>_page_controller.dart` に置いてよい
- 共有 presentation state の Provider も `presentation/shared/<concern>/<concern>_controller.dart` に置いてよい

## 結線ルール

- Repository 実装との結線は `di/` から `ProviderScope` の override で行う
- `repository_impl` 側には原則 `providers.dart` を作らない
- 実装の差し替えや mock 化は Riverpod の Provider override で行う
- Repository の Provider は `repository_interface/providers.dart` に 1 つだけ置く

## モックビルド

- モックビルドは UI チェックやフロー確認を目的とし、`di/mock_overrides.dart` で Repository を fake 実装へ差し替える
- Repository impl を追加・更新するときは、対応する fake Repository を `data/repository_impl/fake/` に**必ず同時に作成・更新する**
- fake Repository は Repository interface の全メソッドを実装し、モックビルドで UI / フロー確認が成立する最低限のダミーデータを返す
- `di/mock_overrides.dart` には、新しく追加した Repository Provider の fake 差し替え override も忘れず追記する
- モックビルドでは fake Repository が `ApiService` を呼ばなくても問題ない
