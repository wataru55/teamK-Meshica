import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/auth_identity.dart';
import 'package:meshica_mobile_app/domain/model/login_authorization_request.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/logout_authorization_request.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// mock build でログイン導線を成功応答にする Repository 実装です。
final class MockAuthRepository implements AuthRepository {
  MockAuthRepository({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  LoginSession? _session;

  @override
  Future<LoginAuthorizationRequest> startLogin({required String email}) async {
    await Future<void>.delayed(mockRepositoryLatency);

    return LoginAuthorizationRequest(
      authorizationUrl: Uri.parse(
        'https://auth.mock/oauth2/authorize?client_id=mock-client&response_type=code&login_hint=$email',
      ),
      callbackUrlScheme: 'meshica-dev',
    );
  }

  @override
  Future<Uri> requestAuthorization(LoginAuthorizationRequest request) async {
    await Future<void>.delayed(mockRepositoryLatency);

    // mock build では外部ブラウザを開かず、Hosted UI 完了後の callback だけを再現する。
    return Uri.parse('meshica-dev://auth/callback?code=mock-code&state=mock');
  }

  @override
  Future<Uri> requestLogout(LogoutAuthorizationRequest request) async {
    await Future<void>.delayed(mockRepositoryLatency);

    return Uri.parse('meshica-dev://auth/logout');
  }

  @override
  Future<LoginResult> completeAuthorizationCallback(Uri callbackUrl) async {
    await Future<void>.delayed(mockRepositoryLatency);

    final session = LoginSession(
      userId: MockAppData.currentUserId,
      accessToken: 'mock-access-token',
      refreshToken: 'mock-refresh-token',
      accessTokenExpiresAt: _now().toUtc().add(const Duration(hours: 1)),
      tokenEndpoint: Uri.parse('https://auth.mock/oauth2/token'),
      clientId: 'mock-client',
    );
    _session = session;

    return LoginResult(
      session: session,
      identity: const AuthIdentity(userId: MockAppData.currentUserId),
      isNewUser: false,
    );
  }

  @override
  Future<LoginSession?> restoreSession() async {
    await Future<void>.delayed(mockRepositoryLatency);

    return _session;
  }

  @override
  Future<String?> ensureValidAccessToken() async {
    await Future<void>.delayed(mockRepositoryLatency);

    return _session?.accessToken;
  }

  @override
  Future<LoginSession> refreshAccessToken(LoginSession session) async {
    await Future<void>.delayed(mockRepositoryLatency);

    final refreshedSession = session.copyWith(
      accessToken: 'mock-access-token-refreshed',
      accessTokenExpiresAt: _now().toUtc().add(const Duration(hours: 1)),
    );
    _session = refreshedSession;

    return refreshedSession;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(mockRepositoryLatency);

    _session = null;
  }
}
