import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';
import 'package:meshica_mobile_app/data/service/local_storage/auth_session_storage_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/flutter_secure_storage_adapter.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/pending_login_transaction.dart';

const _sessionKeys = <AuthSessionStorageKey>[
  AuthSessionStorageKey.sessionUserId,
  AuthSessionStorageKey.sessionAccessToken,
  AuthSessionStorageKey.sessionRefreshToken,
  AuthSessionStorageKey.sessionAccessTokenExpiresAt,
  AuthSessionStorageKey.sessionTokenEndpoint,
  AuthSessionStorageKey.sessionClientId,
];

const _pendingTransactionKeys = <AuthSessionStorageKey>[
  AuthSessionStorageKey.pendingState,
  AuthSessionStorageKey.pendingCodeVerifier,
  AuthSessionStorageKey.pendingAuthorizationEndpoint,
  AuthSessionStorageKey.pendingTokenEndpoint,
  AuthSessionStorageKey.pendingClientId,
  AuthSessionStorageKey.pendingRedirectUri,
];

/// 認証 session store の実装を返します。
final authSessionStoreProvider = Provider<AuthSessionStore>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);

  return SecureStorageAuthSessionStore(secureStorage);
});

/// SecureStorage 上に login session と pending transaction を保存する契約です。
abstract interface class AuthSessionStore {
  Future<LoginSession?> readSession();

  Future<void> writeSession(LoginSession session);

  Future<void> clearSession();

  Future<PendingLoginTransaction?> readPendingTransaction();

  Future<void> writePendingTransaction(PendingLoginTransaction transaction);

  Future<void> clearPendingTransaction();
}

/// `SecureStorage` を使う認証 session store 実装です。
final class SecureStorageAuthSessionStore implements AuthSessionStore {
  const SecureStorageAuthSessionStore(this._secureStorage);

  final SecureStorage _secureStorage;

  @override
  Future<LoginSession?> readSession() async {
    final values = await _readCompleteValues(
      _sessionKeys,
      incompleteMessage: 'Incomplete login session.',
      clearOnIncomplete: true,
    );
    if (values == null) {
      return null;
    }

    return LoginSession(
      userId: values[0],
      accessToken: values[1],
      refreshToken: values[2],
      accessTokenExpiresAt: DateTime.parse(values[3]).toUtc(),
      tokenEndpoint: Uri.parse(values[4]),
      clientId: values[5],
    );
  }

  @override
  Future<void> writeSession(LoginSession session) {
    return Future.wait<void>([
      _writeString(AuthSessionStorageKey.sessionUserId, session.userId),
      _writeString(
        AuthSessionStorageKey.sessionAccessToken,
        session.accessToken,
      ),
      _writeString(
        AuthSessionStorageKey.sessionRefreshToken,
        session.refreshToken,
      ),
      _writeString(
        AuthSessionStorageKey.sessionAccessTokenExpiresAt,
        session.accessTokenExpiresAt.toUtc().toIso8601String(),
      ),
      _writeString(
        AuthSessionStorageKey.sessionTokenEndpoint,
        session.tokenEndpoint.toString(),
      ),
      _writeString(AuthSessionStorageKey.sessionClientId, session.clientId),
    ]);
  }

  @override
  Future<void> clearSession() {
    return Future.wait<void>([
      for (final key in _sessionKeys) _secureStorage.remove(key.value),
    ]);
  }

  @override
  Future<PendingLoginTransaction?> readPendingTransaction() async {
    final values = await _readCompleteValues(
      _pendingTransactionKeys,
      incompleteMessage: 'Incomplete pending login transaction.',
    );
    if (values == null) {
      return null;
    }

    return PendingLoginTransaction(
      state: values[0],
      codeVerifier: values[1],
      authorizationEndpoint: Uri.parse(values[2]),
      tokenEndpoint: Uri.parse(values[3]),
      clientId: values[4],
      redirectUri: Uri.parse(values[5]),
    );
  }

  @override
  Future<void> writePendingTransaction(PendingLoginTransaction transaction) {
    return Future.wait<void>([
      _writeString(AuthSessionStorageKey.pendingState, transaction.state),
      _writeString(
        AuthSessionStorageKey.pendingCodeVerifier,
        transaction.codeVerifier,
      ),
      _writeString(
        AuthSessionStorageKey.pendingAuthorizationEndpoint,
        transaction.authorizationEndpoint.toString(),
      ),
      _writeString(
        AuthSessionStorageKey.pendingTokenEndpoint,
        transaction.tokenEndpoint.toString(),
      ),
      _writeString(
        AuthSessionStorageKey.pendingClientId,
        transaction.clientId,
      ),
      _writeString(
        AuthSessionStorageKey.pendingRedirectUri,
        transaction.redirectUri.toString(),
      ),
    ]);
  }

  @override
  Future<void> clearPendingTransaction() {
    return Future.wait<void>([
      for (final key in _pendingTransactionKeys)
        _secureStorage.remove(key.value),
    ]);
  }

  Future<List<String>?> _readCompleteValues(
    List<AuthSessionStorageKey> keys, {
    required String incompleteMessage,
    bool clearOnIncomplete = false,
  }) async {
    final values = await Future.wait<String?>([
      for (final key in keys) _secureStorage.readString(key.value),
    ]);
    if (values.every((value) => value == null)) {
      return null;
    }

    final completeValues = <String>[];
    for (final value in values) {
      if (value == null) {
        if (clearOnIncomplete) {
          await Future.wait<void>([
            for (final key in keys) _secureStorage.remove(key.value),
          ]);
          return null;
        }
        throw FormatException(incompleteMessage);
      }
      completeValues.add(value);
    }

    return completeValues;
  }

  Future<void> _writeString(AuthSessionStorageKey key, String value) {
    return _secureStorage.writeString(key.value, value);
  }
}
