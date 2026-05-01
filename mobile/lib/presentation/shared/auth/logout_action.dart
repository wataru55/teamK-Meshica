import 'dart:developer' as dev;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/logout_authorization_request.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'logout_action.g.dart';

/// Hosted UI logout に使う Cognito base URL を返します。
final logoutCognitoBaseUrlProvider = Provider<Uri?>((ref) {
  final cognitoUrl = AppConfig.cognitoUrlValue;
  if (cognitoUrl.isEmpty) {
    return null;
  }

  return Uri.parse(cognitoUrl);
});

/// Hosted UI logout 完了時に戻す callback URI を返します。
final logoutRedirectUriProvider = Provider<Uri?>((ref) {
  final authLogoutRedirectUri = AppConfig.authLogoutRedirectUriValue;
  if (authLogoutRedirectUri.isEmpty) {
    return null;
  }

  return Uri.parse(authLogoutRedirectUri);
});

/// 明示ログアウトの一過性アクションを扱う provider です。
@riverpod
class LogoutAction extends _$LogoutAction {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  /// Hosted UI logout 完了後に local session 削除を実行します。
  Future<void> run() async {
    if (state.isLoading) {
      return;
    }

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_execute);
  }

  Future<void> _execute() async {
    final currentSession = ref.read(authSessionControllerProvider);
    final logoutRequest = _createHostedLogoutRequest(currentSession);

    if (logoutRequest != null) {
      final requestLogoutAuthorizationUseCase = ref.read(
        requestLogoutAuthorizationUseCaseProvider,
      );
      final logoutUrl = logoutRequest.logoutUrl.toString();
      dev.log(
        'Opening Cognito Hosted UI logout: $logoutUrl',
        name: 'auth.logout',
      );
      try {
        await requestLogoutAuthorizationUseCase.execute(logoutRequest);
      } on Exception catch (error, stackTrace) {
        dev.log(
          'Cognito Hosted UI logout failed: $logoutUrl',
          name: 'auth.logout',
          error: error,
          stackTrace: stackTrace,
        );
        rethrow;
      }
    }

    await ref.read(logoutUseCaseProvider).execute();
  }

  LogoutAuthorizationRequest? _createHostedLogoutRequest(
    LoginSession? session,
  ) {
    final cognitoBaseUrl = ref.read(logoutCognitoBaseUrlProvider);
    final logoutUri = ref.read(logoutRedirectUriProvider);
    if (session == null || cognitoBaseUrl == null || logoutUri == null) {
      return null;
    }

    return LogoutAuthorizationRequest.cognitoHostedUi(
      cognitoBaseUrl: cognitoBaseUrl,
      clientId: session.clientId,
      logoutUri: logoutUri,
    );
  }
}
