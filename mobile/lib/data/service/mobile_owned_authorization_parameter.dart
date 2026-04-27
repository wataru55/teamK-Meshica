/// mobile 側が Cognito authorization URL へ付与する query parameter です。
enum MobileOwnedAuthorizationParameter {
  codeChallenge,
  codeChallengeMethod,
  redirectUri,
  state,
}

/// [MobileOwnedAuthorizationParameter] を URL query key へ変換します。
extension MobileOwnedAuthorizationParameterKey
    on MobileOwnedAuthorizationParameter {
  String get key {
    return switch (this) {
      MobileOwnedAuthorizationParameter.codeChallenge => 'code_challenge',
      MobileOwnedAuthorizationParameter.codeChallengeMethod =>
        'code_challenge_method',
      MobileOwnedAuthorizationParameter.redirectUri => 'redirect_uri',
      MobileOwnedAuthorizationParameter.state => 'state',
    };
  }
}
