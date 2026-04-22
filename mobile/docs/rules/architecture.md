# アーキテクチャ

Flutter モバイルアプリの**層責務と依存方向の正本**（概念層）。
本ファイルは層の概念、データフロー、依存ルール、各層の責務の輪郭のみを扱う。
書き方・配置・運用の詳細は本ファイルに書かず、以下へ委譲する。

- Dart / Widget / Riverpod の書き方: `coding.md`
- ディレクトリ配置: `layout.md`
- エラー責務: `errors.md`
- テスト: `testing.md`
- DI / LocalStorage / routing などの実装運用: `../reference/` 配下

## 用語

| 用語 | 意味 |
| --- | --- |
| API 契約モデル | `Connect / Protobuf` の生成型。`Data` 層でのみ扱う外部契約の表現 |
| DomainModel | アプリ内部の正規モデル。`Domain` 層で定義し、`Data` / `Presentation` から参照してよい |
| State（PageState） | View が複数の描画値や画面内状態をまとめて扱うときに定義する不変オブジェクト。判断基準は `coding.md` |
| Controller | Riverpod の `Notifier` / `AsyncNotifier`。UseCase を呼び、State を更新する |
| LocalStorage | 端末内に保持する key-value 永続化。詳細は `../reference/local_storage.md` |

## 全体構成

本アプリは `Presentation` `Domain` `Data` の 3 層で構成する。

- 処理の主な流れ: `View -> Controller -> UseCase -> Repository -> ApiService`
- データの主な流れ: `Request Contract Model -> ApiService -> Response Contract Model -> DomainModel -> State -> View`
- Repository interface は `Domain` 層に置き、実装は `Data` 層に置く
- DomainModel は Repository および UI から参照可能なアプリ内の共通モデル
- API 契約モデルは `Data` 層に閉じ込め、Presentation には持ち込まない

**採用技術:** DI と状態管理は Riverpod、画面内 state は `flutter_hooks`、API 契約は Connect / Protobuf、イミュータブルモデルは `freezed` を採用する。運用詳細は `coding.md` および `../reference/` 配下を参照。

## 依存ルール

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

- **View:** Widget で画面を構成し、`State` または `AsyncValue` を監視して描画する。業務ロジックや Repository 呼び出しは持たない。詳細な書き方は `coding.md`。
- **Controller:** Riverpod の `Notifier` / `AsyncNotifier` として、UseCase を呼び State を更新する。
- **State:** 画面描画に必要な値を保持する不変オブジェクト。作る／作らないの判断と `freezed` 優先方針は `coding.md`。

### Domain 層

- **UseCase:** Controller から呼ばれるアプリケーションサービス。業務ルールと処理手順を担い、必要に応じて複数 Repository を組み合わせる。
- **Repository interface:** UseCase が参照する抽象契約。mock / fake へ差し替え可能にする。
- **DomainModel:** アプリ内部の正規モデル。API レスポンス構造や UI 表示都合を持ち込まない。`freezed` 優先（詳細は `coding.md`）。

### Data 層

- **ApiService:** HTTP 通信や外部 SDK との接続を担当する。Domain の概念を持ち込まない。
- **LocalStorage:** 端末ローカルの永続化。抽象と SDK 実装の分離、key ownership の詳細は `../reference/local_storage.md`。
- **API 契約モデル:** Connect / Protobuf の生成型。API 変更の影響を `Data` 層に閉じ込める。
- **Repository impl:** Repository interface を実装し、API 契約モデルと DomainModel の相互変換を行う。外部例外の共通例外への変換責務は `errors.md` と `../reference/exception_types.md`。
