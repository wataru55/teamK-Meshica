# 例外型と Connect code 対応表

`AppException` サブクラスの用途と、Connect エラーコードからのマッピングの詳細。

上位ルールは `../rules/errors.md`。

## 配置

`lib/core/exception/app_exception.dart` に集約する。

## 想定例外型

| 例外型 | 用途 |
| --- | --- |
| `AppException` | アプリ内で共通利用する基底例外 |
| `NetworkException` | 通信失敗（接続不可、タイムアウト） |
| `AuthException` | 認証失敗、セッション切れ |
| `PermissionException` | 権限不足 |
| `DeviceLocationException` | 位置情報取得失敗。`DeviceLocationFailureReason` で `permissionDenied` / `serviceDisabled` / `timeout` / `unavailable` を保持する |
| `ImageUploadException` | S3 直接画像アップロード失敗。`ImageUploadFailureReason` で `processingFailed` / `invalidCandidate` / `expiredPresignedPost` / `s3UploadFailed` を保持する |
| `NotFoundException` | 要求リソースが存在しない |
| `ValidationException` | サーバ側バリデーション失敗 |
| `DomainException` | 業務ルール違反（マッチ不成立等） |
| `RequestCanceledException` | ユーザー操作や画面破棄に伴うキャンセル |
| `UnknownDomainException` | 上記のいずれにも当てはまらない未分類失敗 |

- 全例外は `message`, `cause`, `stackTrace` を持つ。
- `message` はログ、監視、UI 表示の第一候補に使うためのメッセージ。最終的な表示可否は `../rules/errors.md` の文言優先順位表で判断する。
- `cause` には元の SDK 例外を保持し、監視やデバッグで参照できるようにする。

位置情報取得の専用例外は `mobile/docs/design-doc/location.md` のエラー定義を正とする。`geolocator` の例外型と名前衝突しないように、アプリ内例外名は `DeviceLocation` prefix を付ける。

## Connect code とアプリ内例外の対応

Repository レイヤーで `connect.ConnectException` を受けた際、`Code` ごとに下記の `AppException` サブクラスへ変換する。共通変換関数は `lib/data/repository_impl/repository_exception_mapper.dart` の `mapRepositoryException`。

| Connect code | App exception |
| --- | --- |
| `canceled` | `RequestCanceledException` |
| `deadlineExceeded`, `unavailable` | `NetworkException` |
| `unauthenticated` | `AuthException` |
| `permissionDenied` | `PermissionException` |
| `notFound` | `NotFoundException` |
| `invalidArgument`, `outOfRange` | `ValidationException` |
| `alreadyExists`, `resourceExhausted`, `failedPrecondition`, `aborted` | `DomainException` |
| `unknown`, `unimplemented`, `internal`, `dataLoss` | `UnknownDomainException` |
| `unknown` かつ `cause` が `http2.TransportException` | `NetworkException`（接続レイヤ起因として降格） |

## HTTP/2 transport 例外の扱い

connectrpc は `http2` パッケージ由来の `TransportException` を `ConnectException.from(err)` で包み、`Code.unknown` を付けて返すことがある。この場合の実体は TCP/TLS / HTTP/2 の接続断（例: CloudFront や ALB の idle timeout で `RST_STREAM` → `TransportConnectionException(errorCode: 10 CONNECT_ERROR)`）であり、サーバ側ビジネスロジックの失敗ではない。`mapRepositoryException` は以下の両方を `NetworkException` に変換する。

- `http2.TransportException`（直接 throw されるケース）
- `ConnectException(Code.unknown, ..., cause: http2.TransportException)`

`cause` には元の `TransportException` を保持するため、ログや監視では `errorCode` や RST_STREAM code を辿れる。

## 再 throw の書き方

```dart
Future<UserProfile> fetchUserProfile() async {
  try {
    final response = await _client.fetchUserProfile(FetchUserProfileRequest());
    return response.toDomain();
  } on Exception catch (e, st) {
    Error.throwWithStackTrace(mapRepositoryException(e, st), st);
  }
}
```
