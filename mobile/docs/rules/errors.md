# エラーハンドリング

レイヤ別エラー処理方針と文言の扱いの正本。
Dart 言語としての catch の書き方は `coding.md`。
AppException サブクラス一覧と Connect code 対応表は `../reference/exception_types.md`。

## 基本方針

- **API エラーハンドリング:** API エラーは必ず **Repository レイヤー** で処理し、Domain / Presentation に生の外部例外を漏らさない。
- Repository は失敗を `AppException` 配下の共通例外へ変換して throw する。
- UseCase は必要な業務判断だけを行い、想定外例外は `rethrow` で上位に委ねる。
- Controller は `AsyncValue.error` で State に表現するか、`ActionProvider` 経由で UI ハンドリングに委ねる。
- View は例外を直接 `catch` しない。`AsyncValue` または `handleAsyncValue` 経由で扱う。
- エラー UI の標準コンポーネントは `AlertDialogSheet.error` を基本とし、画面全体を占有する失敗表示では `ErrorStateView` を使ってよい。

## レイヤ別の責務

### Repository レイヤー

- ApiService から受け取った外部例外（ネットワーク、HTTP ステータス、Connect エラー等）を Domain 例外に変換する。
- 変換できない未知例外は生で throw せず `UnknownDomainException` などにラップする（SDK 例外を Domain に漏らさない）。
- 共通変換は `lib/data/repository_impl/repository_exception_mapper.dart` の `mapRepositoryException` を使う。
- `connect.ConnectException` は `Code` ごとに `AppException` サブクラスへ変換する。詳細な対応表は `../reference/exception_types.md`。
- 元のスタックトレースは throw 時の第 2 引数ではなく、`AppException.stackTrace` に保持する。
- `http2.TransportException`（`TransportConnectionException` / `StreamTransportException` を含む）および、それらを `cause` に持つ `ConnectException(Code.unknown)` は接続レイヤの失敗として `NetworkException` に分類する。HTTP/2 の `errorCode` や CloudFront / ALB の RST_STREAM 起因を `UnknownDomainException` に潰さない。
- Repository では `on Exception catch (e, st)` で受け、`Error.throwWithStackTrace(mapRepositoryException(e, st), st)` で再 throw する。

### UseCase レイヤー

- 業務判断に関わる例外のみ `on` 句で明示的に扱う。
- それ以外は `rethrow` して Controller に伝搬する。
- 呼び出し元が区別すべき失敗が複数あるなら、Domain 例外の種類で表現する。
- 例: 再ログイン導線を分岐したい場合だけ `on AuthException` を捕まえる。

### Controller / Presentation レイヤー

- `AsyncNotifier` で扱う場合は `AsyncValue.guard` を基本にする。
- 一過性アクションは `<動詞>ActionProvider` + `ref.handleAsyncValue` で扱う（詳細は `../reference/riverpod_action_provider.md`）。
- エラー表示の UI は、用途ごとにダイアログ / スナックバー / インライン表示を使い分ける。
- ページ全体の読み込み失敗や再試行導線を伴う失敗は、ダイアログで十分なら `AlertDialogSheet.error`、full-screen の失敗状態を見せるなら `ErrorStateView` を使い分ける。
- フォーム入力中の項目単位エラーや送信中の補助メッセージだけを、インライン表示にする。

## エラー文言の優先順位

基本方針はサーバー文言を優先することだが、通信・認証・キャンセルなどクライアント状態に依存する失敗については、ユーザー向け文言の安定性と導線整合を優先してクライアント既定文言を使う。以下の表は、この基本方針を例外種別ごとに具体化したもの。

| 例外型 | 表示文言の第一候補 | 方針 |
| --- | --- | --- |
| `ValidationException` | サーバー message | 入力誤りや業務上の差し戻しは、サーバーが返した具体文言を優先する |
| `DomainException` | サーバー message | 業務ルール違反はサーバーの説明を優先する |
| `NotFoundException` | サーバー message | 対象が存在しない理由をサーバーが返すならその文言を優先する |
| `NetworkException` | クライアント既定文言 | 通信失敗はネットワーク状態依存のため、ユーザー向けの安定した文言を使う |
| `AuthException` | クライアント既定文言 | 認証切れや再ログイン導線はクライアント側の誘導文言を優先する |
| `PermissionException` | クライアント既定文言 | 権限制約の見せ方は画面導線と合わせて制御する |
| `ImageUploadException` | クライアント既定文言 | S3 error body や presigned policy 詳細を見せず、用途別 UI の安定した文言を使う |
| `RequestCanceledException` | クライアント既定文言 | raw message を見せず、必要なら無表示または穏当なキャンセル文言にする |
| `UnknownDomainException` | クライアント既定文言 | 内部情報や `toString()` をそのまま表示しない |

- サーバー文言を第一候補にするケースでも、message が空ならクライアント既定文言へフォールバックする。
- `error.toString()` をそのままユーザー向け文言に使うのは避ける。
- ログや監視向けの詳細情報は `message` / `cause` / `stackTrace` で保持し、UI 表示とは分ける。

## 例外型の要約

- 基底は `AppException`、`lib/core/exception/app_exception.dart` に集約する。
- 全例外は `message`, `cause`, `stackTrace` を持つ。
- `message` はログ、監視、UI 表示の第一候補に使うためのメッセージであり、最終的な表示可否は上記の優先順位で判断する。
- `cause` には元の SDK 例外を保持し、監視やデバッグで参照できるようにする。
- サブクラス一覧と Connect code 対応表は `../reference/exception_types.md`。

## 実装例

```dart
Future<UserProfile> fetchUserProfile() async {
  try {
    final response = await _client.fetchUserProfile(FetchUserProfileRequest());
    return response.toDomain();
  } on Exception catch (e, st) {
    throw mapRepositoryException(e, st);
  }
}
```

```dart
Future<void> execute() async {
  try {
    await repository.fetchUserProfile();
  } on AuthException {
    rethrow;
  }
}
```
