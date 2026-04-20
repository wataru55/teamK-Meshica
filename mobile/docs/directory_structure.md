# ディレクトリ構成

## 目的

このドキュメントは、アーキテクチャに対応する具体的なディレクトリ配置ルールを定義するためのものです。
レイヤ責務や依存方向は `docs/architecture.md` を参照してください。

## 基本方針

- レイヤ構成は `presentation` `domain` `data` に分ける
- 画面単位の実装は `presentation/pages/<page>` 配下に集約する
- 画面をまたいで再利用する UI は `presentation/components` に置く
- 複数ページで共有する presentation 用 state は `presentation/shared` に置く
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
- Dart 側からは `core/config/` が `String.fromEnvironment` などでラップして読み出す。
  `dart_defines/` は値の入れ物、`core/config/` は Dart 向けの型付きアクセス層という責務分担とする

### `test/`

- ユニットテスト、Widget テスト、必要に応じて integration テストを配置する
- 本番コードと同じ関心単位でディレクトリを揃える
- integration テストを分ける場合は `test/integration/` のように整理してよい

## `lib/` 配下

### `di/`

- Provider override を使った実装結線を集約する
- レイヤそのものではなく、アプリ起動時の composition root として扱う

主な配置先:

- `provider_overrides.dart`: 現在のビルドで使う override 一覧の入口
- `prod_overrides.dart`: 本番実装を結線する override
- `mock_overrides.dart`: モックビルド用の override

補足:

- `main.dart` は `ProviderScope(overrides: ...)` を組み立てるだけに留める
- Provider の定義自体は `data` `domain` `presentation` の責務に近い場所へ置く

### `core/`

- アプリ全体で共有する基盤機能を配置する
- 業務知識を持たない共通処理のみを置く

主な配置先:

- `config/`: 環境設定、flavor、アプリ基盤の設定値。`dart_defines/` の JSON 値を Dart から型付きで読むラッパを置く
- `constant/`: アプリ全体で共有する定数
- `routing/`: 画面遷移、ルート定義
- `exception/`: 共通例外、失敗表現（詳細は `error_handling.md`）
- `local_storage/`: local storage の抽象契約。non-sensitive / sensitive の分類を含む
- `theme/`: ThemeData、カラー、タイポグラフィ

`routing/` の運用ルール:

- `go_router` を使う。ルートは `go_router_builder` の `TypedGoRoute` で定義する。
- 画面 Widget から URL 文字列を直接組み立てない。型付きルートクラス経由で遷移する。
- ルート定義は `core/routing/` に集約し、各 `presentation/pages/<page>/` からは参照のみ行う。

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
- `service/local_storage/`: `SharedPreferences` や secure storage など端末永続化の SDK 実装
- `repository_impl/`: Domain の repository interface 実装

補足:

- API 契約モデルは `data` 層に閉じ込める
- 原則として API 契約モデル用の共通ディレクトリは作らない
- API 契約モデルと DomainModel の変換は `repository_impl` で行う
- local storage の SDK 依存も `data` 層に閉じ込める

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
- 実装クラスとの結線は Provider override で行う

### `presentation/`

- UI と画面状態を扱う層
- 共有 UI と画面単位の実装を分けて配置する

主な配置先:

- `components/`: 複数ページで再利用する UI 部品
- `shared/`: 複数ページで共有する presentation 用 state
- `pages/`: 画面単位の実装

`presentation/shared/` は任意です。
基本は画面単位の state を `pages/<page>/state` に置き、複数画面で共有する必要がある場合のみ使用します。

## `presentation/pages/<page>/` 配下

各画面は次の単位で整理します。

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
- 画面描画に必要な state モデルも同じ `state/` に置く
- `xxx_page_controller.dart` と `xxx_page_state.dart` を対で管理する
- 画面専用の Provider 定義は `xxx_page_controller.dart` に置いてよい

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

- `data/service/providers.dart` には ApiService などの Provider を置く
- `data/service/local_storage/` には storage SDK とその adapter / Provider を置く
- `domain/repository_interface/providers.dart` には Repository 抽象の Provider を置く
- `domain/usecase/providers.dart` には UseCase の Provider を置く
- Provider override の一覧と実装結線は `di/` に集約する
- 画面専用の Controller Provider は `presentation/pages/<page>/state/<page>_page_controller.dart` に置いてよい
- 共有 presentation state の Provider も `presentation/shared/<concern>/<concern>_controller.dart` に置いてよい
- Repository 実装との結線は `di/` から `ProviderScope` の override で行い、`repository_impl` 側には原則 `providers.dart` を作らない
- 実装の差し替えや mock 化は Riverpod の Provider override で行う

### local storage の配置

- non-sensitive な key-value は `PreferencesStorage` として扱い、`SharedPreferences` 実装へつなぐ
- sensitive な key-value は `SecureStorage` として扱い、secure storage 実装へつなぐ
- storage の抽象は `core/local_storage/`、SDK 実装は `data/service/local_storage/` に置く
- `SharedPreferences` の stream 化は adapter に混ぜず、同ディレクトリ配下の data source で snapshot と変更通知を扱う
- `SharedPreferences.getInstance()` のような起動時初期化は `di/prod_overrides.dart` で行う
- feature ごとの key 定義は raw provider に散らさず、将来的な concern ごとの store / repository が所有する

### enum と extension の配置

- `enum` は用途ごとに `domain` `data` `presentation` `core` の適切な場所へ近接配置する
- `extension` も用途ごとに近接配置し、専用の共通ディレクトリを前提にしない
- 業務 enum は `domain/model/` 付近、画面専用 enum や extension は `presentation/pages/<page>/` 配下を優先する
- アプリ基盤に属する enum や extension のみ `core/` 配下に置いてよい

### モックビルドとテスト

- モックビルドは UI チェックやフロー確認を目的とし、`di/mock_overrides.dart` で Repository を fake 実装へ差し替える
- モックビルド用の fake Repository は `data/repository_impl/fake/` に置いてよい
- モックビルドでは fake Repository が `ApiService` を呼ばなくても問題ない
- `test/` 配下のテストには `mockito` を用いる
- Widget / Controller / UseCase のテストでは Repository を mock 化し、Repository impl のテストでは ApiService を mock 化する

## 運用メモ

- 機能数が増えて `data/` `domain/` 配下が肥大化した場合は、配下を feature 単位でサブディレクトリ分割してよい
- ただし、レイヤ責務と依存方向は `docs/architecture.md` の定義を維持する
