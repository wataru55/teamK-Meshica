import 'dart:math';

const _oauthRandomChars =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

/// PKCE code verifier や OAuth state に使うランダム文字列の用途です。
enum AuthRandomStringPurpose {
  /// PKCE S256 の code verifier として使うランダム値です。
  codeVerifier,

  /// callback 検証用の OAuth state として使うランダム値です。
  state,
}

extension on AuthRandomStringPurpose {
  int get length {
    return switch (this) {
      AuthRandomStringPurpose.codeVerifier => 128,
      AuthRandomStringPurpose.state => 43,
    };
  }
}

/// OAuth / PKCE 用に URL-safe なランダム文字列を生成します。
final class AuthRandomStringGenerator {
  const AuthRandomStringGenerator({Random? random}) : _random = random;

  final Random? _random;

  /// [purpose] ごとに決めた長さでランダム文字列を生成します。
  String generate(AuthRandomStringPurpose purpose) {
    final random = _random ?? Random.secure();
    return List.generate(
      purpose.length,
      (_) => _oauthRandomChars[random.nextInt(_oauthRandomChars.length)],
    ).join();
  }
}
