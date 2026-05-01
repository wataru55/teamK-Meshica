import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

/// Presentation で表示するエラーメッセージを例外から解決します。
String resolveErrorMessage(Object error) {
  return switch (error) {
    NetworkException _ => t.common.errorMessages.network,
    AuthException _ => t.common.errorMessages.auth,
    PermissionException _ => t.common.errorMessages.permission,
    NotFoundException(:final message) when message.trim().isNotEmpty => message,
    NotFoundException _ => t.common.errorMessages.notFound,
    ValidationException(:final message) when message.trim().isNotEmpty =>
      message,
    ValidationException _ => t.common.errorMessages.validation,
    DomainException(:final message) when message.trim().isNotEmpty => message,
    DomainException _ => t.common.errorMessages.domain,
    RequestCanceledException _ => t.common.errorMessages.requestCanceled,
    ImageUploadException _ => t.common.errorMessages.imageUpload,
    UnknownDomainException _ => t.common.errorMessages.unknown,
    AppException _ => t.common.errorMessages.unknown,
    FormatException(:final message) when message.trim().isNotEmpty => message,
    _ => t.common.errorMessages.unknown,
  };
}
