import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/auth_identity.dart';
import 'package:meshica_mobile_app/domain/model/login_authorization_request.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/validation/login_email_validator.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<AuthRepository>()])
import 'login_page_controller_test.mocks.dart';

void main() {
  group('LoginPageController', () {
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
      test('ログイン flow が成功したら success になり session を保持する', () async {
        final phases = <LoginPagePhase>[];
        final subscription = container.listen<LoginPageState>(
          loginPageControllerProvider,
          (_, next) => phases.add(next.phase),
        );
        addTearDown(subscription.close);
        when(
          authRepository.startLogin(email: 'user@cyberagent.co.jp'),
        ).thenAnswer((_) async => _authorizationRequest);
        when(
          authRepository.requestAuthorization(_authorizationRequest),
        ).thenAnswer((_) async => _callbackUrl);
        when(
          authRepository.completeAuthorizationCallback(_callbackUrl),
        ).thenAnswer((_) async => _loginResult);

        final controller = container.read(loginPageControllerProvider.notifier);
        controller.updateEmail(' user@cyberagent.co.jp ');
        final result = await controller.submit();

        final state = container.read(loginPageControllerProvider);
        expect(result, _loginResult);
        expect(state.phase, LoginPagePhase.success);
        expect(state.result, _loginResult);
        expect(container.read(authSessionControllerProvider), _loginSession);
        expect(
          phases,
          containsAllInOrder([
            LoginPagePhase.validating,
            LoginPagePhase.starting,
            LoginPagePhase.redirecting,
            LoginPagePhase.completing,
            LoginPagePhase.success,
          ]),
        );
        verify(
          authRepository.startLogin(email: 'user@cyberagent.co.jp'),
        ).called(1);
        verify(
          authRepository.requestAuthorization(_authorizationRequest),
        ).called(1);
        verify(
          authRepository.completeAuthorizationCallback(_callbackUrl),
        ).called(1);
      });
    });

    group('異常系', () {
      test('メールアドレス形式が不正なら repository を呼ばず validation failure にする', () async {
        final controller = container.read(loginPageControllerProvider.notifier);
        controller.updateEmail('invalid-email');

        final result = await controller.submit();

        final state = container.read(loginPageControllerProvider);
        expect(result, isNull);
        expect(state.phase, LoginPagePhase.failure);
        expect(
          state.validationResult,
          LoginEmailValidationResult.invalidFormat,
        );
        expect(state.hasAuthenticationFailure, isFalse);
        verifyNever(authRepository.startLogin(email: anyNamed('email')));
      });

      test('ログイン開始が失敗したら入力値を保持して authentication failure にする', () async {
        when(
          authRepository.startLogin(email: 'user@cyberagent.co.jp'),
        ).thenThrow(const NetworkException(message: 'request failed'));
        final controller = container.read(loginPageControllerProvider.notifier);
        controller.updateEmail('user@cyberagent.co.jp');

        final result = await controller.submit();

        final state = container.read(loginPageControllerProvider);
        expect(result, isNull);
        expect(state.email, 'user@cyberagent.co.jp');
        expect(state.phase, LoginPagePhase.failure);
        expect(state.failure, isA<NetworkException>());
        expect(state.hasAuthenticationFailure, isTrue);
        expect(container.read(authSessionControllerProvider), isNull);
      });
    });
  });
}

final _authorizationRequest = LoginAuthorizationRequest(
  authorizationUrl: Uri.parse('https://auth.example.com/oauth2/authorize'),
  callbackUrlScheme: 'meshica-dev',
);

final _callbackUrl = Uri.parse(
  'meshica-dev://auth/callback?code=code&state=state',
);

final _loginSession = LoginSession(
  userId: 'user-1',
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
  accessTokenExpiresAt: DateTime.utc(2026, 4, 27, 12),
  tokenEndpoint: Uri.parse('https://auth.example.com/oauth2/token'),
  clientId: 'client-id',
);

final _loginResult = LoginResult(
  session: _loginSession,
  identity: const AuthIdentity(userId: 'user-1'),
  isNewUser: false,
);
