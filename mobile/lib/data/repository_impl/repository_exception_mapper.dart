import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';

/// Repository 境界で捕捉した例外をアプリ内共通例外へ変換します。
///
/// Repository 実装では `on Exception catch` からこの関数を呼び、
/// 元のスタックトレースを保つために `Error.throwWithStackTrace` で
/// 再 throw します。
AppException mapRepositoryException(
  Exception exception,
  StackTrace stackTrace,
) {
  return switch (exception) {
    final AppException appException => appException,
    final connect.ConnectException connectException => _mapConnectException(
      connectException,
      stackTrace,
    ),
    _ => UnknownDomainException(
      message: exception.toString(),
      cause: exception,
      stackTrace: stackTrace,
    ),
  };
}

AppException _mapConnectException(
  connect.ConnectException exception,
  StackTrace stackTrace,
) {
  final message = _resolveMessage(exception);

  return switch (exception.code) {
    connect.Code.canceled => RequestCanceledException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
    connect.Code.deadlineExceeded ||
    connect.Code.unavailable => NetworkException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
    connect.Code.unauthenticated => AuthException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
    connect.Code.permissionDenied => PermissionException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
    connect.Code.notFound => NotFoundException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
    connect.Code.invalidArgument ||
    connect.Code.outOfRange => ValidationException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
    connect.Code.alreadyExists ||
    connect.Code.resourceExhausted ||
    connect.Code.failedPrecondition ||
    connect.Code.aborted => DomainException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
    connect.Code.unknown ||
    connect.Code.unimplemented ||
    connect.Code.internal ||
    connect.Code.dataLoss => UnknownDomainException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
  };
}

String _resolveMessage(connect.ConnectException exception) {
  final message = exception.message.trim();
  return message.isNotEmpty ? message : exception.toString();
}
