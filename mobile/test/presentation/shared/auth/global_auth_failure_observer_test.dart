import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/global_auth_failure_observer.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/logout_action.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<AuthRepository>()])
import 'global_auth_failure_observer_test.mocks.dart';

final _authFailureProvider =
    NotifierProvider<_AuthFailureNotifier, AsyncValue<void>>(
      _AuthFailureNotifier.new,
    );

final class _AuthFailureNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  void fail(Object error) {
    state = AsyncValue.error(error, StackTrace.current);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('正常系', () {
    test('AuthExceptionを検知したらsessionを削除する', () async {
      final authRepository = MockAuthRepository();
      when(authRepository.logout()).thenAnswer((_) async {});
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(authRepository)],
        observers: [GlobalAuthFailureObserver()],
      );
      addTearDown(container.dispose);
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      container
          .read(_authFailureProvider.notifier)
          .fail(const AuthException(message: 'unauthenticated'));
      await Future<void>.delayed(Duration.zero);

      expect(container.read(authSessionControllerProvider), isNull);
      verify(authRepository.logout()).called(1);
    });
  });

  group('異常系', () {
    test('NetworkExceptionでは自動ログアウトしない', () async {
      final authRepository = MockAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(authRepository)],
        observers: [GlobalAuthFailureObserver()],
      );
      addTearDown(container.dispose);
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      container
          .read(_authFailureProvider.notifier)
          .fail(const NetworkException(message: 'network failed'));
      await Future<void>.delayed(Duration.zero);

      expect(container.read(authSessionControllerProvider), _loginSession);
      verifyNever(authRepository.logout());
    });

    test('明示ログアウトActionのAuthExceptionでは自動ログアウトしない', () async {
      final authRepository = MockAuthRepository();
      when(authRepository.requestLogout(any)).thenAnswer(
        (_) async => throw const AuthException(message: 'hosted logout failed'),
      );
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          logoutCognitoBaseUrlProvider.overrideWithValue(
            Uri.parse('https://auth.example.com'),
          ),
          logoutRedirectUriProvider.overrideWithValue(
            Uri.parse('meshica-dev://auth/logout'),
          ),
        ],
        observers: [GlobalAuthFailureObserver()],
      );
      addTearDown(container.dispose);
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      await container.read(logoutActionProvider.notifier).run();
      verify(authRepository.requestLogout(any)).called(1);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(authSessionControllerProvider), _loginSession);
      verifyNever(authRepository.logout());
    });
  });
}

final _loginSession = LoginSession(
  userId: 'user-1',
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
  accessTokenExpiresAt: DateTime.utc(2026, 4, 30, 12),
  tokenEndpoint: Uri.parse('https://auth.example.com/oauth2/token'),
  clientId: 'client-1',
);
