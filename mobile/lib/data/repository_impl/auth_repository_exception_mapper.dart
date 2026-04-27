import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:oauth2/oauth2.dart' as oauth2;

/// 認証 flow 固有の例外を、UI に詳細を漏らさない共通例外へ変換します。
AppException mapAuthRepositoryException(
  Exception exception,
  StackTrace stackTrace,
) {
  return switch (exception) {
    final AppException appException => appException,
    final oauth2.AuthorizationException authException => AuthException(
      message: authException.description ?? authException.error,
      cause: authException,
      stackTrace: stackTrace,
    ),
    final FormatException formatException => AuthException(
      message: formatException.message,
      cause: formatException,
      stackTrace: stackTrace,
    ),
    _ => mapRepositoryException(exception, stackTrace),
  };
}
