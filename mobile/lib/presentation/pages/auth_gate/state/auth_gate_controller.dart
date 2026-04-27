import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/auth_gate/state/auth_gate_state.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_gate_controller.g.dart';

/// 保存済み session の復元・refresh・認証分岐を扱う controller です。
@riverpod
class AuthGateController extends _$AuthGateController {
  @override
  Future<AuthGateState> build() {
    return _resolveSession();
  }

  /// 失敗状態から session 判定をやり直します。
  Future<void> retry() async {
    state = const AsyncValue.data(
      AuthGateState(phase: AuthGatePhase.checkingSession),
    );
    state = await AsyncValue.guard(_resolveSession);
  }

  /// 保存済み session を破棄し、再ログイン導線へ進めます。
  Future<void> restartLogin() async {
    await ref.read(logoutUseCaseProvider).execute();
    ref.read(authSessionControllerProvider.notifier).clear();
    state = const AsyncValue.data(
      AuthGateState(phase: AuthGatePhase.unauthenticated),
    );
  }

  Future<AuthGateState> _resolveSession() async {
    try {
      state = const AsyncValue.data(
        AuthGateState(phase: AuthGatePhase.checkingSession),
      );
      final session = await ref
          .read(restoreLoginSessionUseCaseProvider)
          .execute();
      if (session == null) {
        ref.read(authSessionControllerProvider.notifier).clear();
        return const AuthGateState(phase: AuthGatePhase.unauthenticated);
      }

      if (!session.shouldRefreshAccessTokenAt(DateTime.now().toUtc())) {
        ref.read(authSessionControllerProvider.notifier).setSession(session);
        return const AuthGateState(phase: AuthGatePhase.authenticated);
      }

      state = const AsyncValue.data(
        AuthGateState(phase: AuthGatePhase.refreshing),
      );
      final refreshedSession = await ref
          .read(refreshAccessTokenUseCaseProvider)
          .execute(session);
      ref
          .read(authSessionControllerProvider.notifier)
          .setSession(refreshedSession);
      return const AuthGateState(phase: AuthGatePhase.authenticated);
    } on AuthException {
      await ref.read(logoutUseCaseProvider).execute();
      ref.read(authSessionControllerProvider.notifier).clear();
      return const AuthGateState(phase: AuthGatePhase.unauthenticated);
    } on Exception catch (error) {
      return AuthGateState(phase: AuthGatePhase.failure, error: error);
    }
  }
}
