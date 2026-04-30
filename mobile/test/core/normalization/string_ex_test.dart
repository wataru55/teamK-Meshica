import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/normalization/string_ex.dart';

void main() {
  group('正常系', () {
    test('nullの場合はnullを返す', () {
      const String? value = null;

      expect(value.trimmedNonEmptyOrNull, isNull);
    });

    test('空文字の場合はnullを返す', () {
      expect(''.trimmedNonEmptyOrNull, isNull);
    });

    test('空白だけの場合はnullを返す', () {
      expect('   '.trimmedNonEmptyOrNull, isNull);
    });

    test('前後に空白がある場合はtrim済みの値を返す', () {
      expect('  user-1  '.trimmedNonEmptyOrNull, 'user-1');
    });
  });
}
