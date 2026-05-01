import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/logout_authorization_request.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/logout_action.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<AuthRepository>()])
import 'logout_action_test.mocks.dart';

void main() {
  group('正常系', () {
    late MockAuthRepository authRepository;
    late ProviderContainer container;

    setUp(() {
      authRepository = MockAuthRepository();
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          logoutCognitoBaseUrlProvider.overrideWithValue(null),
          logoutRedirectUriProvider.overrideWithValue(null),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('local session削除成功時にin-memory sessionを維持する', () async {
      when(authRepository.logout()).thenAnswer((_) async {});
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      await container.read(logoutActionProvider.notifier).run();

      expect(container.read(authSessionControllerProvider), _loginSession);
      expect(container.read(logoutActionProvider).hasError, isFalse);
      verify(authRepository.logout()).called(1);
      verifyNever(authRepository.requestLogout(any));
    });

    test('Hosted UI logout成功後にlocal sessionを削除する', () async {
      final calls = <String>[];
      container.dispose();
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          logoutCognitoBaseUrlProvider.overrideWithValue(
            Uri.parse('https://auth.example.com'),
          ),
          logoutRedirectUriProvider.overrideWithValue(
            Uri.parse('meshica-dev://auth/logout'),
          ),
        ],
      );
      when(authRepository.requestLogout(any)).thenAnswer((_) async {
        calls.add('hosted');
        return Uri.parse('meshica-dev://auth/logout');
      });
      when(authRepository.logout()).thenAnswer((_) async {
        calls.add('local');
      });
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      await container.read(logoutActionProvider.notifier).run();

      expect(calls, ['hosted', 'local']);
      expect(container.read(authSessionControllerProvider), _loginSession);
      expect(container.read(logoutActionProvider).hasError, isFalse);
      final request =
          verify(
                authRepository.requestLogout(captureAny),
              ).captured.single
              as LogoutAuthorizationRequest;
      expect(request.callbackUrlScheme, 'meshica-dev');
      expect(request.logoutUrl.host, 'auth.example.com');
      expect(request.logoutUrl.path, '/logout');
      expect(request.logoutUrl.queryParameters['client_id'], 'client-1');
      expect(
        request.logoutUrl.queryParameters['logout_uri'],
        'meshica-dev://auth/logout',
      );
      verify(authRepository.logout()).called(1);
    });

    test('実行中は二重実行しない', () async {
      final completer = Completer<void>();
      when(authRepository.logout()).thenAnswer((_) => completer.future);
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      final first = container.read(logoutActionProvider.notifier).run();
      final second = container.read(logoutActionProvider.notifier).run();
      completer.complete();
      await Future.wait([first, second]);

      verify(authRepository.logout()).called(1);
    });
  });

  group('異常系', () {
    late MockAuthRepository authRepository;
    late ProviderContainer container;

    setUp(() {
      authRepository = MockAuthRepository();
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          logoutCognitoBaseUrlProvider.overrideWithValue(null),
          logoutRedirectUriProvider.overrideWithValue(null),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('local session削除失敗時はin-memory sessionを維持する', () async {
      when(authRepository.logout()).thenThrow(
        const UnknownDomainException(message: 'secure storage failed'),
      );
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      await container.read(logoutActionProvider.notifier).run();

      expect(container.read(authSessionControllerProvider), _loginSession);
      expect(container.read(logoutActionProvider).hasError, isTrue);
      verify(authRepository.logout()).called(1);
    });

    test('Hosted UI logout失敗時はlocal sessionを削除しない', () async {
      container.dispose();
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          logoutCognitoBaseUrlProvider.overrideWithValue(
            Uri.parse('https://auth.example.com'),
          ),
          logoutRedirectUriProvider.overrideWithValue(
            Uri.parse('meshica-dev://auth/logout'),
          ),
        ],
      );
      when(authRepository.requestLogout(any)).thenThrow(
        const UnknownDomainException(message: 'hosted logout failed'),
      );
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      await container.read(logoutActionProvider.notifier).run();

      expect(container.read(authSessionControllerProvider), _loginSession);
      expect(container.read(logoutActionProvider).hasError, isTrue);
      verify(authRepository.requestLogout(any)).called(1);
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
