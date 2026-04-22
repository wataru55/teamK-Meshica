import 'package:meshica_mobile_app/i18n/strings.g.dart';

enum LoginEmailValidationResult { empty, invalidFormat }

final class LoginEmailValidator {
  const LoginEmailValidator._();

  static LoginEmailValidationResult? validate(String rawEmail) {
    final email = rawEmail.trim();

    if (email.isEmpty) {
      return LoginEmailValidationResult.empty;
    }

    if (!email.contains('@cyberagent.')) {
      return LoginEmailValidationResult.invalidFormat;
    }

    return null;
  }
}

String resolveLoginEmailValidationMessage(
  LoginEmailValidationResult validationResult,
) {
  return switch (validationResult) {
    LoginEmailValidationResult.empty => t.login.validation.emptyEmail,
    LoginEmailValidationResult.invalidFormat =>
      t.login.validation.invalidFormat,
  };
}
