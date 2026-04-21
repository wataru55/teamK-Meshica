import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/presentation/shared/validation/login_email_validator.dart';

void main() {
  group('LoginEmailValidator.validate', () {
    test('returns empty when the email is blank after trimming', () {
      expect(
        LoginEmailValidator.validate('   '),
        LoginEmailValidationResult.empty,
      );
    });

    test(
      'returns invalidFormat when the email is outside the allowed domain',
      () {
        expect(
          LoginEmailValidator.validate('test@example.com'),
          LoginEmailValidationResult.invalidFormat,
        );
      },
    );

    test('returns null when the email matches the expected domain pattern', () {
      expect(LoginEmailValidator.validate('test@cyberagent.email'), isNull);
    });
  });
}
