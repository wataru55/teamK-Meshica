# ディレクトリ配置

`lib/` 配下および `test/` の配置ルールの正本。
レイヤ責務と依存方向は `architecture.md`、Dart / Widget の書き方は `coding.md` を参照。
DI / LocalStorage / routing の詳細は `../reference/` 配下。

## 基本方針

- レイヤ構成は `presentation` `domain` `data` に分ける
- 画面単位の実装は `presentation/pages/<page>` 配下に集約する
- 画面をまたいで再利用する UI は `presentation/components` に置く
- 複数ページで共有する presentation 用 state は `presentation/shared` に置く
- page の root file は `XxxPage` を中心に保ち、大きい UI の塊は `ui/components/` へ分割する
- UI ローカル state は Widget 内で Hooks を使って持ち、custom hook が必要な場合のみ `ui/hooks` を使う
- `assets/` と `test/` は `lib/` の外に置く
- ディレクトリ名は `presentation` を正とし、`presentaion` は使わない

## 推奨構成

```text
.
├── assets/
├── dart_defines/
│   ├── dev.json
│   ├── production.json
│   └── staging.json
├── lib/
│   ├── di/
│   │   ├── provider_overrides.dart
│   │   ├── prod_overrides.dart
│   │   └── mock_overrides.dart
│   ├── core/
│   │   ├── config/
│   │   ├── constant/
│   │   ├── exception/
│   │   ├── local_storage/
│   │   ├── routing/
│   │   └── theme/
│   ├── data/
│   │   ├── repository_impl/
│   │   │   └── fake/
│   │   └── service/
│   │       ├── connect/
│   │       │   ├── connect_providers.dart
│   │       │   ├── generated/
│   │       │   └── transport.dart
│   │       ├── local_storage/
│   │       └── providers.dart
│   ├── domain/
│   │   ├── model/
│   │   ├── repository_interface/
│   │   │   └── providers.dart
│   │   └── usecase/
│   │       └── providers.dart
│   └── presentation/
│       ├── components/
│       ├── shared/
│       │   └── <concern>/
│       │       ├── <concern>_controller.dart
│       │       └── <concern>_state.dart
│       ├── pages/
│       │   └── <page>/
│       │       ├── extension/
│       │       ├── state/
│       │       │   ├── <page>_page_controller.dart
│       │       │   └── <page>_page_state.dart
│       │       └── ui/
│       │           ├── components/
│       │           ├── hooks/
│       │           └── page/
└── test/
```

## ルートディレクトリ

### `assets/`

- 画像、フォント、アイコン、静的 JSON などを配置する
- Flutter の `pubspec.yaml` で管理する

### `dart_defines/`

- `--dart-define-from-file` で読み込む環境別 JSON を配置する
- `dev.json` `staging.json` `production.json` を Git 管理する
- 秘密情報は置かず、アプリ起動に必要な非秘密設定だけを置く
- Dart 側からは `core/config/` が `String.fromEnvironment` などでラップして読み出す

### `test/`

- ユニットテスト、Widget テスト、必要に応じて integration テストを配置する
- 本番コードと同じ関心単位でディレクトリを揃える
- integration テストを分ける場合は `test/integration/` のように整理してよい
- 詳細は `testing.md`

## `lib/` 配下

### `di/`

- Provider override を使った実装結線を集約する
- レイヤそのものではなく、アプリ起動時の composition root として扱う
- 詳細は `../reference/di_provider_layout.md`

### `core/`

- アプリ全体で共有する基盤機能を配置する
- 業務知識を持たない共通処理のみを置く

主な配置先:

- `config/`: 環境設定、flavor、アプリ基盤の設定値。`dart_defines/` の JSON 値を Dart から型付きで読むラッパを置く
- `constant/`: アプリ全体で共有する定数
- `routing/`: 画面遷移、ルート定義（詳細は `../reference/routing.md`）
- `exception/`: 共通例外、失敗表現（詳細は `errors.md` と `../reference/exception_types.md`）
- `local_storage/`: local storage の抽象契約。non-sensitive / sensitive の分類を含む（詳細は `../reference/local_storage.md`）
- `theme/`: ThemeData、カラー、タイポグラフィ

補足:

- `core` は業務知識を持たないものに限定する
- `enum` や `extension` のための共通ディレクトリは基本作らず、関心ごとの近い場所へ置く

### `data/`

- 外部 I/O とその実装詳細を扱う層
- API 通信、生成された API 契約モデル、Repository 実装を置く

主な配置先:

- `service/`: API クライアント、外部 SDK 接続、生成コードの配置
- `service/providers.dart`: ApiService などの Provider 定義
- `service/connect/generated/`: Connect / Protobuf の生成コード
- `service/local_storage/`: `SharedPreferences` や secure storage など端末永続化の SDK 実装（詳細は `../reference/local_storage.md`）
- `repository_impl/`: Domain の repository interface 実装

補足:

- API 契約モデルは `data` 層に閉じ込める
- 原則として API 契約モデル用の共通ディレクトリは作らない
- API 契約モデルと DomainModel の変換は `repository_impl` で行う

### `domain/`

- アプリ固有の業務ルールを扱う層
- UI や API の詳細から独立した契約を置く

主な配置先:

- `repository_interface/`: Repository の抽象
- `repository_interface/providers.dart`: Repository 抽象の Provider 定義
- `model/`: DomainModel
- `usecase/`: ユースケース実装
- `usecase/providers.dart`: UseCase の Provider 定義

補足:

- Repository の Provider は `repository_interface/providers.dart` に 1 つだけ置く
- 実装クラスとの結線は Provider override で行う（詳細は `../reference/di_provider_layout.md`）

### `presentation/`

- UI と画面状態を扱う層
- 共有 UI と画面単位の実装を分けて配置する

主な配置先:

- `components/`: 複数ページで再利用する UI 部品
- `shared/`: 複数ページで共有する presentation 用 state
- `pages/`: 画面単位の実装

`presentation/shared/` は任意。基本は画面単位の state を `pages/<page>/state` に置き、複数画面で共有する必要がある場合のみ使用する。

## `presentation/pages/<page>/` 配下

各画面は次の単位で整理する。

```text
presentation/
  pages/
    user/
      state/
        user_page_controller.dart
        user_page_state.dart
      ui/
        components/
          user_list_tile.dart
        hooks/
          use_user_search_form.dart
        page/
          user_page.dart
```

### `state/`

- Riverpod の `Notifier` / `AsyncNotifier` を置く
- 画面描画に必要な state モデルを作る場合は同じ `state/` に置く
- `xxx_page_controller.dart` と `xxx_page_state.dart` を対で管理する
- 画面専用の Provider 定義は `xxx_page_controller.dart` に置いてよい
- `AsyncValue<DomainModel>` や単一値だけで十分な画面では、`xxx_page_state.dart` を必須にしない（判断基準は `coding.md`）

### `extension/`

- DomainModel や PageState の表示専用派生値を置く
- 画面に閉じる表示整形は `presentation/pages/<page>/extension/` を優先する
- 複数ページで共有する場合だけ `presentation/shared/` 側へ寄せる
- 表示整形の extension に、入力正規化や業務ロジックを混ぜない
- UI 用 extension は表示専用派生値に限定し、不要な `trim` やデータ正規化を持ち込まない（詳細は `coding.md`）

### `ui/components/`

- そのページだけで使う UI 部品を置く
- 他ページでも使うようになったら `presentation/components/` へ移す

### `ui/hooks/`

- custom hook が必要な場合のみ置く
- `useTextEditingController` など標準 Hook で足りる場合はファイル分割しない
- 命名は `use_xxx.dart` とし、UI ローカルな関心に閉じる

### `ui/page/`

- 画面の root Widget を置く
- `HookConsumerWidget` を基本形とし、Controller の state を監視して描画する
- page file は root の public page class を中心に保ち、単一 page 内の中規模以上の UI は `ui/components/` へ切り出す
- page file に private widget class を大量に抱え込まず、小さな補助だけを page 内に残す

## 配置ルール

### 共有 UI とページ内 UI の使い分け

- 複数画面で利用する UI は `presentation/components/`
- 単一画面で閉じる UI は `presentation/pages/<page>/ui/components/`

### state の使い分け

- 基本は `presentation/pages/<page>/state/` に置く
- 複数ページで共有する presentation 用 state のみ `presentation/shared/<concern>/` に置く
- 業務状態は Controller の state として表現し、UI ローカル state は Widget 内の Hooks で持つ
- custom hook が必要な場合のみ `presentation/pages/<page>/ui/hooks/` を使う

### DomainModel と PageState の使い分け

- `domain/model/` はアプリ内部の正規モデル
- `presentation/pages/<page>/state/` の `*_page_state.dart` は画面描画用の state
- API 由来の生成型を Presentation へ直接持ち込まない

### DI の配置

DI と Provider 配置の詳細は `../reference/di_provider_layout.md`。
骨子のみここに残す:

- `data/service/providers.dart` には ApiService 抽象ごとの Provider を集約して置き、Connect 実装単位の個別 Provider（`connectXxxApiServiceProvider` 等）は作らない
- `domain/repository_interface/providers.dart` には Repository 抽象の Provider を置く
- `domain/usecase/providers.dart` には UseCase の Provider を置く
- Provider override の一覧と実装結線は `di/` に集約する

### local storage の配置

詳細は `../reference/local_storage.md`。骨子:

- 抽象は `core/local_storage/`、SDK 実装は `data/service/local_storage/` に置く

### enum と extension の配置

- `enum` は用途ごとに `domain` `data` `presentation` `core` の適切な場所へ近接配置する
- `extension` も用途ごとに近接配置し、専用の共通ディレクトリを前提にしない
- 業務 enum は `domain/model/` 付近、画面専用 enum や extension は `presentation/pages/<page>/` 配下を優先する
- アプリ基盤に属する enum や extension のみ `core/` 配下に置いてよい

### モックビルドとテスト

- モックビルドは UI チェックやフロー確認を目的とし、`di/mock_overrides.dart` で Repository を fake 実装へ差し替える
- Repository impl を追加・更新するときは、対応する fake Repository を `data/repository_impl/fake/` に**必ず同時に作成・更新する**
- fake Repository は Repository interface の全メソッドを実装し、モックビルドで UI / フロー確認が成立する最低限のダミーデータを返す
- モックビルドでは fake Repository が `ApiService` を呼ばなくても問題ない
- `test/` 配下のテスト規約は `testing.md`

## 運用メモ

- 機能数が増えて `data/` `domain/` 配下が肥大化した場合は、配下を feature 単位でサブディレクトリ分割してよい
- ただし、レイヤ責務と依存方向は `architecture.md` の定義を維持する
