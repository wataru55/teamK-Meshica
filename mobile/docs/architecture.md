# アーキテクチャ

## 目的

このドキュメントは、Flutter モバイルアプリの標準アーキテクチャと実装ルールを定義するためのものです。
機能追加や改修時は、本ドキュメントのレイヤ責務と依存方向を原則として扱います。

## 全体構成

![Architecture](./architecture_fig.jpg)

本アプリは `Presentation` `Domain` `Data` の 3 層で構成します。

- 処理の主な流れは `View -> Controller -> UseCase -> Repository -> ApiService` とする
- データの主な流れは `Request Contract Model -> ApiService -> Response Contract Model -> DomainModel -> State -> View` とする
- Repository interface は `Domain` 層に置き、実装は `Data` 層に置く
- DomainModel は Repository および UI から参照可能なアプリ内の共通モデルとする
- API 契約モデルは `Data` 層に閉じ込め、Presentation には持ち込まない

## 依存ルール

依存方向は次の通りです。

- `Presentation -> Domain`: 許可
- `Data -> Domain`: 許可
- `Domain -> Presentation`: 禁止
- `Domain -> Data`: 禁止
- `Presentation -> Data`: 禁止

追加ルール:

- View から UseCase や Repository を直接呼ばない
- Controller から Repository を直接呼ばない。必ず UseCase を経由する
- ApiService は DomainModel を返さない。Connect / Protobuf の生成型または外部 I/O に近いデータを扱う
- Repository が API 契約モデルと DomainModel の変換責務を持つ

## 各層の責務

| 層 | 主な責務 | 主な要素 |
| --- | --- | --- |
| Presentation | ユーザー入力の受付、画面状態の保持、描画 | View, Controller, State |
| Domain | アプリ固有の業務ルール、ユースケース、抽象化 | UseCase, Repository interface, DomainModel |
| Data | 外部 API や永続化との接続、API 契約モデルの管理、Repository 実装 | ApiService, Connect / Protobuf generated models, Repository impl |

### Presentation 層

#### View

- Flutter Widget で画面を構成する
- `State` を監視して描画する
- ユーザー操作を `Controller` に伝える
- 業務ロジック、API 契約モデルの変換、Repository 呼び出しは持たない

#### Controller

- Riverpod の `Notifier` または `AsyncNotifier` を前提とする
- UseCase を呼び出し、取得した DomainModel を画面用 `State` に反映する
- ローディング、成功、失敗などの画面状態を制御する

#### State

- View が描画に必要とする値を保持する不変オブジェクトとする
- 基本は画面単位で定義する
- ただし、状態によって責務やふるまいが大きく変わる場合は複数に分割してよい
- DomainModel を参照してよい

### Domain 層

#### UseCase

- 全機能で必須とする
- Controller から呼ばれるアプリケーションサービスとして扱う
- 業務ルールや処理手順の定義を担う
- 必要に応じて複数の Repository を組み合わせる

#### Repository interface

- Domain 層に配置する
- UseCase から参照する抽象契約とする
- テストや開発時に mock / fake へ差し替えられる構造にする

#### DomainModel

- アプリケーション内部で使う正規のモデルとする
- API のレスポンス構造や UI 表示都合を直接持ち込まない
- Repository と Presentation の双方から参照してよい

### Data 層

#### ApiService

- HTTP 通信や外部 SDK との接続を担当する
- リクエスト送信、レスポンス受信、ステータスコードやエラーの一次処理を行う
- Domain の概念は持ち込まない

#### API 契約モデル

- `Connect / Protobuf` の生成型を API 契約モデルとして扱う
- 原則として API 契約モデル用の共通ディレクトリは作らない
- API 変更の影響を `Data` 層に閉じ込める

#### Repository impl

- Domain 層の Repository interface を実装する
- ApiService と API 契約モデルを利用して外部データを取得・送信する
- API 契約モデルから DomainModel へのマッピングを行う
- 必要であれば DomainModel からリクエスト用の生成型への変換もここで行う

## ディレクトリ構成

アーキテクチャドキュメントでは、レイヤ構成が分かる高レベルの構成のみを扱います。
詳細な配置ルールは `docs/directory_structure.md` を参照してください。

```text
.
├── assets/
├── lib/
│   ├── di/
│   ├── core/
│   ├── data/
│   ├── domain/
│   └── presentation/
└── test/
```

```text
lib/
  di/
    provider_overrides.dart
    prod_overrides.dart
    mock_overrides.dart
  core/
    config/
    constant/
    routing/
    exception/
    theme/
  data/
    service/
      connect/
        generated/
      providers.dart
    repository_impl/
  domain/
    repository_interface/
      providers.dart
    model/
    usecase/
      providers.dart
  presentation/
    components/
    shared/
    pages/
```

方針:

- `di` はレイヤではなく、Provider override を使った実装結線を集約する composition root とする
- `core` にはアプリ横断の共通機能を置く
- `core/config` には環境設定や flavor などのアプリ基盤設定を置く
- `core/constant` にはアプリ全体で共有する定数のみを置く
- `data` `domain` `presentation` はレイヤに対応させる
- Provider 定義は層ルートではなく、`service` `repository_interface` `usecase` など責務に近い配下へ置く
- 実装との結線やビルド種別ごとの差し替えは `di/` に集約し、`main.dart` に override を並べすぎない
- `presentation/pages` 配下に画面単位の実装をまとめる
- 複数画面で共有する presentation 用 state は `presentation/shared` に置く
- `assets/` と `test/` は Flutter の標準構成に合わせて `lib/` の外に置く
- `enum` と `extension` は共通ディレクトリへ集約せず、関心ごとの近い場所へ置く

## 実装ルール

### DI と状態管理

- DI とアプリケーション状態管理には Riverpod を用いる
- Controller は Riverpod の `Notifier` / `AsyncNotifier` で実装する
- Repository interface と実装の結線は Riverpod Provider で行う
- Provider override の定義は `lib/di/` に集約する
- `ApiService` と `UseCase` の Provider は、それぞれ `service` `usecase` 配下の `providers.dart` に置く
- Repository の Provider は `repository_interface/providers.dart` にのみ置き、実装との結線は Provider override で行う
- mock 差し替えは Provider override を使って行える構成にする

### 画面内 state

- 画面内で閉じる一時的な state には `flutter_hooks` を用いる
- 例: `TextEditingController` `TabController` フォーム入力中の値、選択中タブ
- Riverpod と Hooks の両方を使う画面では `HookConsumerWidget` を基本形とする
- custom hook が必要な場合のみ `presentation/pages/<page>/ui/hooks/` に切り出す
- Hooks は UI ローカルな状態に限定し、業務状態や共有状態は Controller の `State` に寄せる

### モデルの使い分け

- API 入出力は Connect / Protobuf の生成型で表現する
- アプリ内部の標準表現は DomainModel とする
- View は原則 API 契約モデルを知らない
- 表示用の整形値が必要な場合は `State` で吸収する

### UseCase の設計

- UseCase は 1 つのユーザー操作または業務目的に対応させる
- Controller には業務ロジックを溜めず、UseCase に寄せる
- Repository をまたぐ処理順序や条件分岐は UseCase に置く

### Repository の設計

- Repository interface は Domain に、実装は Data に置く
- Repository impl が API 契約モデルと DomainModel の変換責務を持つ
- ApiService には業務判断を持たせない

### モックビルドとテスト

- モックビルドは UI チェックやフロー確認を主目的とし、Repository を fake 実装へ差し替えてよい
- モックビルドで使う fake Repository は `ApiService` を呼ばなくてよい
- `test/` でのテストには `mockito` を用いる
- Widget / Controller / UseCase のテストでは Repository を mock 化し、Repository impl のテストでは ApiService を mock 化する


mock に差し替える場合は、Riverpod の Provider override により `UserRepository` interface の実装を fake / mock に置き換える。
    
