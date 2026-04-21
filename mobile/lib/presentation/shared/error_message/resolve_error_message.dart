import 'package:meshica_mobile_app/core/exception/app_exception.dart';

/// Presentation で表示するエラーメッセージを例外から解決します。
String resolveErrorMessage(Object error) {
  return switch (error) {
    AppException(:final message) when message.trim().isNotEmpty => message,
    FormatException(:final message) when message.trim().isNotEmpty => message,
    _ => error.toString(),
  };
}
