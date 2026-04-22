enum LoginEmailValidationResult {
  empty('メールアドレスを入力してください。'),
  invalidFormat('社員番号@cyberagent.email の形式で入力してください。')
  ;

  const LoginEmailValidationResult(this.message);

  final String message;
}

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
