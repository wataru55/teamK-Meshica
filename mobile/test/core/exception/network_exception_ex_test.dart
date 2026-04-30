import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/exception/network_exception_ex.dart';

void main() {
  group('正常系', () {
    test('HTTP 504 を timeout として扱う', () {
      const error = NetworkException(message: 'HTTP 504');

      expect(error.isTimeoutNetworkError, isTrue);
    });

    test('deadline を timeout として扱う', () {
      const error = NetworkException(message: 'deadline exceeded');

      expect(error.isTimeoutNetworkError, isTrue);
    });

    test('timeout を timeout として扱う', () {
      const error = NetworkException(message: 'connection timeout');

      expect(error.isTimeoutNetworkError, isTrue);
    });

    test('timed out を timeout として扱う', () {
      const error = NetworkException(message: 'request timed out');

      expect(error.isTimeoutNetworkError, isTrue);
    });

    test('timeout 系ではない通信失敗は false を返す', () {
      const error = NetworkException(message: 'offline');

      expect(error.isTimeoutNetworkError, isFalse);
    });
  });
}
