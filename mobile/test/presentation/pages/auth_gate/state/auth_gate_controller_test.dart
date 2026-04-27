import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/auth_gate/state/auth_gate_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/auth_gate/state/auth_gate_state.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<AuthRepository>()])
import 'auth_gate_controller_test.mocks.dart';

void main() {
  group('AuthGateController', () {
    late MockAuthRepository authRepository;
    late ProviderContainer container;

    setUp(() {
      authRepository = MockAuthRepository();
      container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(authRepository)],
      );
    });

    tearDown(() {
      container.dispose();
    });

    group('正常系', () {
      test('保存済み session がなければ未認証へ進む', () async {
        when(authRepository.restoreSession()).thenAnswer((_) async => null);
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        final state = await _waitForAuthGateState(
          container,
          (state) => !state.isResolving,
        );

        expect(state.phase, AuthGatePhase.unauthenticated);
        expect(container.read(authSessionControllerProvider), isNull);
        expect(container.read(currentUserIdProvider), isNull);
        verify(authRepository.restoreSession()).called(1);
      });

      test('有効期限内の session を復元して認証済みへ進む', () async {
        final session = _loginSession(
          accessTokenExpiresAt: DateTime.now().toUtc().add(
            const Duration(hours: 1),
          ),
        );
        when(authRepository.restoreSession()).thenAnswer((_) async => session);
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        final state = await _waitForAuthGateState(
          container,
          (state) => !state.isResolving,
        );

        expect(state.phase, AuthGatePhase.authenticated);
        expect(container.read(authSessionControllerProvider), session);
        expect(container.read(currentUserIdProvider), session.userId);
        verify(authRepository.restoreSession()).called(1);
        verifyNever(authRepository.refreshAccessToken(any));
      });

      test('期限前 refresh 対象の session を更新して認証済みへ進む', () async {
        final expiredSession = _loginSession(
          accessTokenExpiresAt: DateTime.now().toUtc().add(
            const Duration(minutes: 1),
          ),
        );
        final refreshedSession = expiredSession.copyWith(
          accessToken: 'refreshed-access-token',
          accessTokenExpiresAt: DateTime.now().toUtc().add(
            const Duration(hours: 1),
          ),
        );
        when(
          authRepository.restoreSession(),
        ).thenAnswer((_) async => expiredSession);
        when(
          authRepository.refreshAccessToken(expiredSession),
        ).thenAnswer((_) async => refreshedSession);
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        final state = await _waitForAuthGateState(
          container,
          (state) => !state.isResolving,
        );

        expect(state.phase, AuthGatePhase.authenticated);
        expect(container.read(authSessionControllerProvider), refreshedSession);
        verify(authRepository.refreshAccessToken(expiredSession)).called(1);
      });
    });

    group('異常系', () {
      test('refresh が AuthException なら session を削除して未認証へ進む', () async {
        final expiredSession = _loginSession(
          accessTokenExpiresAt: DateTime.now().toUtc().subtract(
            const Duration(minutes: 1),
          ),
        );
        when(
          authRepository.restoreSession(),
        ).thenAnswer((_) async => expiredSession);
        when(
          authRepository.refreshAccessToken(expiredSession),
        ).thenThrow(const AuthException(message: 'refresh token expired'));
        when(authRepository.logout()).thenAnswer((_) async {});
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        final state = await _waitForAuthGateState(
          container,
          (state) => !state.isResolving,
        );

        expect(state.phase, AuthGatePhase.unauthenticated);
        expect(container.read(authSessionControllerProvider), isNull);
        verify(authRepository.logout()).called(1);
      });

      test('refresh が通信失敗なら retry 可能な failure へ進む', () async {
        final expiredSession = _loginSession(
          accessTokenExpiresAt: DateTime.now().toUtc().subtract(
            const Duration(minutes: 1),
          ),
        );
        when(
          authRepository.restoreSession(),
        ).thenAnswer((_) async => expiredSession);
        when(
          authRepository.refreshAccessToken(expiredSession),
        ).thenThrow(const NetworkException(message: 'network disconnected'));
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        final state = await _waitForAuthGateState(
          container,
          (state) => !state.isResolving,
        );

        expect(state.phase, AuthGatePhase.failure);
        expect(state.error, isA<NetworkException>());
        expect(container.read(authSessionControllerProvider), isNull);
        verifyNever(authRepository.logout());
      });

      test('ログインし直しでは session を削除して未認証へ進む', () async {
        final expiredSession = _loginSession(
          accessTokenExpiresAt: DateTime.now().toUtc().subtract(
            const Duration(minutes: 1),
          ),
        );
        when(
          authRepository.restoreSession(),
        ).thenAnswer((_) async => expiredSession);
        when(
          authRepository.refreshAccessToken(expiredSession),
        ).thenThrow(const NetworkException(message: 'network disconnected'));
        when(authRepository.logout()).thenAnswer((_) async {});
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);
        await _waitForAuthGateState(
          container,
          (state) => state.phase == AuthGatePhase.failure,
        );

        await container
            .read(authGateControllerProvider.notifier)
            .restartLogin();

        final state = container.read(authGateControllerProvider).requireValue;
        expect(state.phase, AuthGatePhase.unauthenticated);
        expect(container.read(authSessionControllerProvider), isNull);
        verify(authRepository.logout()).called(1);
      });
    });
  });
}

ProviderSubscription<AsyncValue<AuthGateState>> _keepAliveController(
  ProviderContainer container,
) {
  return container.listen(authGateControllerProvider, (_, _) {});
}

Future<AuthGateState> _waitForAuthGateState(
  ProviderContainer container,
  bool Function(AuthGateState state) predicate,
) async {
  for (var i = 0; i < 20; i += 1) {
    final state = container.read(authGateControllerProvider).asData?.value;
    if (state != null && predicate(state)) {
      return state;
    }
    await Future<void>.delayed(Duration.zero);
  }

  return container.read(authGateControllerProvider).requireValue;
}

LoginSession _loginSession({required DateTime accessTokenExpiresAt}) {
  return LoginSession(
    userId: 'user-1',
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
    accessTokenExpiresAt: accessTokenExpiresAt,
    tokenEndpoint: Uri.parse('https://auth.example.com/oauth2/token'),
    clientId: 'client-id',
  );
}
