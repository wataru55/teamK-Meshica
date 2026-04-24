import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:http2/transport.dart' as http2;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';

/// Repository 境界で捕捉した例外をアプリ内共通例外へ変換します。
///
/// Repository 実装では `on Exception catch` からこの関数を呼び、
/// 戻り値の [AppException.stackTrace] に元のスタックトレースを保持したまま
/// throw します。
AppException mapRepositoryException(
  Exception exception,
  StackTrace stackTrace,
) {
  return switch (exception) {
    final AppException appException => appException,
    final SocketException socketException => NetworkException(
      message: _resolveSocketExceptionMessage(socketException),
      cause: socketException,
      stackTrace: stackTrace,
    ),
    final connect.ConnectException connectException => _mapConnectException(
      connectException,
      stackTrace,
    ),
    final http2.TransportException transportException =>
      _mapHttp2TransportException(transportException, stackTrace),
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
  // connectrpc は http/2 transport 由来のエラーを `ConnectException.from(err)`
  // で包み、cause に `TransportException` 系の例外を保持する。
  // `Code.unknown` に落ちてきたものの実体が接続レイヤの失敗なら
  // `NetworkException` に降格して扱う。
  if (exception.code == connect.Code.unknown &&
      exception.cause is http2.TransportException) {
    return _mapHttp2TransportException(
      exception.cause! as http2.TransportException,
      stackTrace,
      fallbackMessage: _resolveMessage(exception),
    );
  }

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

AppException _mapHttp2TransportException(
  http2.TransportException exception,
  StackTrace stackTrace, {
  String? fallbackMessage,
}) {
  final message = _resolveTransportMessage(exception) ?? fallbackMessage ?? '';
  return NetworkException(
    message: message,
    cause: exception,
    stackTrace: stackTrace,
  );
}

String? _resolveTransportMessage(http2.TransportException exception) {
  final raw = exception.toString().trim();
  return raw.isNotEmpty ? raw : null;
}

String _resolveMessage(connect.ConnectException exception) {
  final message = exception.message.trim();
  return message.isNotEmpty ? message : exception.toString();
}

String _resolveSocketExceptionMessage(SocketException exception) {
  final message = exception.message.trim();
  return message.isNotEmpty ? message : exception.toString();
}
