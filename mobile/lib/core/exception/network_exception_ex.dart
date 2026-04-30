import 'package:meshica_mobile_app/core/exception/app_exception.dart';

extension NetworkExceptionEx on NetworkException {
  /// 504 / deadline / timeout 系の通信失敗かどうかを返します。
  bool get isTimeoutNetworkError {
    final normalizedMessage = message.toLowerCase();
    return normalizedMessage.contains('http 504') ||
        normalizedMessage.contains('deadline') ||
        normalizedMessage.contains('timeout') ||
        normalizedMessage.contains('timed out');
  }
}
