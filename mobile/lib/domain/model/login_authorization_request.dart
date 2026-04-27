import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_authorization_request.freezed.dart';

/// システムブラウザで Cognito Hosted UI を開くための認可リクエストです。
///
/// `AuthRepository.startLogin` から Presentation へ返す値で、UI はこの URL と
/// callback scheme だけを使ってブラウザ起動を依頼します。
/// `PendingLoginTransaction` は `state` / `codeVerifier` など検証用の一時値を
/// 含むため、Data 層内部の保存・照合用として扱い、UI へ公開しません。
@freezed
abstract class LoginAuthorizationRequest with _$LoginAuthorizationRequest {
  const LoginAuthorizationRequest._();

  /// [authorizationUrl] は mobile 管理の PKCE / state query を付与済みの URL です。
  const factory LoginAuthorizationRequest({
    required Uri authorizationUrl,
    required String callbackUrlScheme,
  }) = _LoginAuthorizationRequest;
}
