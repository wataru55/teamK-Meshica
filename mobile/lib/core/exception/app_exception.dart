/// アプリ内で共通利用する基底例外です。
///
/// Repository 実装は外部 SDK や通信層の例外を [AppException] に変換し、
/// Domain / Presentation が vendor 固有の例外型へ依存しないようにします。
abstract class AppException implements Exception {
  const AppException({required this.message, this.cause, this.stackTrace});

  /// ログ出力や UI 側の分岐で利用するメッセージです。
  final String message;

  /// デバッグや構造化ログで参照するための元例外です。
  final Object? cause;

  /// Repository 境界で捕捉したスタックトレースです。
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// 通信失敗やタイムアウト時の例外です。
final class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

/// 認証情報が不足している、または無効になった場合の例外です。
final class AuthException extends AppException {
  const AuthException({required super.message, super.cause, super.stackTrace});
}

/// 認可不足で処理を実行できない場合の例外です。
final class PermissionException extends AppException {
  const PermissionException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

/// 端末の現在地取得に失敗した理由です。
enum DeviceLocationFailureReason {
  /// 位置情報権限が拒否されました。
  permissionDenied,

  /// 端末の位置情報サービスが無効です。
  serviceDisabled,

  /// 現在地取得がタイムアウトしました。
  timeout,

  /// 位置情報を利用できない、または原因を特定できない失敗です。
  unavailable,
}

/// 端末の現在地取得に失敗した場合の例外です。
final class DeviceLocationException extends AppException {
  const DeviceLocationException({
    required this.reason,
    required super.message,
    super.cause,
    super.stackTrace,
  });

  /// 失敗理由に対応する安定したログ向け message で例外を生成します。
  factory DeviceLocationException.fromReason({
    required DeviceLocationFailureReason reason,
    required Object cause,
    required StackTrace stackTrace,
  }) {
    return DeviceLocationException(
      reason: reason,
      message: switch (reason) {
        DeviceLocationFailureReason.permissionDenied =>
          'device location permission denied',
        DeviceLocationFailureReason.serviceDisabled =>
          'device location service disabled',
        DeviceLocationFailureReason.timeout =>
          'device location request timed out',
        DeviceLocationFailureReason.unavailable =>
          'device location unavailable',
      },
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// 呼び出し元が UI state へ写像するための失敗分類です。
  final DeviceLocationFailureReason reason;
}

/// S3 直接画像アップロードで失敗した理由です。
enum ImageUploadFailureReason {
  /// EXIF 削除、resize、quality 圧縮などの画像前処理に失敗しました。
  processingFailed,

  /// 候補画像、または backend 返却条件との整合が不正です。
  invalidCandidate,

  /// S3 presigned POST の有効期限が切れています。
  expiredPresignedPost,

  /// S3 への multipart/form-data POST が失敗しました。
  s3UploadFailed,
}

/// S3 直接画像アップロード固有の失敗を表す例外です。
final class ImageUploadException extends AppException {
  const ImageUploadException({
    required this.reason,
    required super.message,
    super.cause,
    super.stackTrace,
  });

  /// 呼び出し元が UI state へ写像するための失敗分類です。
  final ImageUploadFailureReason reason;
}

/// 要求したリソースが存在しない場合の例外です。
final class NotFoundException extends AppException {
  const NotFoundException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

/// リクエスト内容やパラメータが不正な場合の例外です。
final class ValidationException extends AppException {
  const ValidationException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

/// 業務ルールにより処理を継続できない場合の例外です。
final class DomainException extends AppException {
  const DomainException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

/// リクエストが完了前にキャンセルされた場合の例外です。
final class RequestCanceledException extends AppException {
  const RequestCanceledException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

/// 既知の分類に当てはまらない失敗を表す例外です。
final class UnknownDomainException extends AppException {
  const UnknownDomainException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}
