# アーキテクチャ

## 目的

このドキュメントは、Flutter モバイルアプリの標準アーキテクチャと実装ルールを定義するためのものです。
機能追加や改修時は、本ドキュメントのレイヤ責務と依存方向を原則として扱います。

具体的なディレクトリ配置は `docs/directory_structure.md` を、Dart / Widget の書き方規約は `docs/dart_coding_rule.md` を参照してください。

## 用語

| 用語 | 意味 |
| --- | --- |
| API 契約モデル | `Connect / Protobuf` の生成型。`Data` 層でのみ扱う外部契約の表現 |
| DomainModel | アプリ内部の正規モデル。`Domain` 層で定義し、`Data` / `Presentation` から参照してよい |
| State（PageState） | View が描画に必要な値を保持する不変オブジェクト。基本は画面単位で定義する |
| Controller | Riverpod の `Notifier` / `AsyncNotifier`。UseCase を呼び、State を更新する |
| LocalStorage | 端末内に保持する key-value 永続化。機密性に応じて non-sensitive と sensitive を分ける |

## 全体構成

![Architecture](./architecture_fig.jpg)

本アプリは `Presentation` `Domain` `Data` の 3 層で構成します。
図は補助情報であり、本文と齟齬がある場合は本文を正とします。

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
- Widget の選択（`StatelessWidget` / `ConsumerWidget` / `HookConsumerWidget` / `HookWidget`）は `docs/dart_coding_rule.md` を参照する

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

#### LocalStorage

- 端末ローカルの永続化は `Data` 層で扱う
- storage SDK の直接利用は `data/service/local_storage/` に閉じ込める
- non-sensitive な値は `SharedPreferences`、sensitive な値は secure storage を使い分ける
- feature や Controller から raw な SDK や string key を直接触らない
- 関心ごとの key ownership は store / repository に寄せる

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
lib/
  di/            # Provider override を集約する composition root
  core/          # アプリ横断の共通機能（業務知識を持たない）
  data/          # 外部 I/O、API 契約モデル、Repository 実装
  domain/        # 業務ルール、UseCase、Repository interface、DomainModel
  presentation/  # UI、画面状態、共有 UI
```

## 実装ルール

### DI と状態管理

- DI とアプリケーション状態管理には Riverpod を用いる
- Controller は Riverpod の `Notifier` / `AsyncNotifier` で実装する
- Repository interface と実装の結線は Riverpod Provider で行う
- Provider override の定義は `lib/di/` に集約する
- `ApiService` と `UseCase` の Provider は、それぞれ `service` `usecase` 配下の `providers.dart` に置く
- `SharedPreferences` の初期化と override は `lib/di/` で行い、`main.dart` は bootstrap に留める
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

### LocalStorage の設計

- local storage の抽象は `core/local_storage/` に置いてよい
- SDK 依存の実装は `data/service/local_storage/` に置く
- `PreferencesStorage` は設定値やフラグなどの non-sensitive な key-value を扱う
- `SharedPreferences` adapter は薄い read / write に留め、stream と snapshot の責務はその上位の data source に置く
- `SecureStorage` は token や session credential などの sensitive な key-value を扱う
- feature が必要とする永続化は、将来的に concern ごとの store / repository を介して扱う
- `SharedPreferences` や secure storage package を画面や UseCase から直接 import しない

### モックビルドとテスト

- モックビルドは UI チェックやフロー確認を主目的とし、Repository を fake 実装へ差し替えてよい
- モックビルドで使う fake Repository は `ApiService` を呼ばなくてよい
- `test/` でのテストには `mockito` を用いる
- Widget / Controller / UseCase のテストでは Repository を mock 化し、Repository impl のテストでは ApiService を mock 化する
- mock / fake への差し替えは、Riverpod の Provider override により Repository interface の実装を置き換える形で行う
