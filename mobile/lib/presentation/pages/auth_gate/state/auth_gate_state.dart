import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_gate_state.freezed.dart';

/// `AuthGate` が扱う認証判定フェーズです。
enum AuthGatePhase {
  checkingSession,
  refreshing,
  authenticated,
  unauthenticated,
  failure,
}

/// アプリ起動時の session 復元と認証分岐の状態です。
@freezed
abstract class AuthGateState with _$AuthGateState {
  const AuthGateState._();

  const factory AuthGateState({
    @Default(AuthGatePhase.checkingSession) AuthGatePhase phase,
    Object? error,
  }) = _AuthGateState;

  /// 認証状態の判定または refresh 処理中なら true を返します。
  bool get isResolving => switch (phase) {
    AuthGatePhase.checkingSession || AuthGatePhase.refreshing => true,
    AuthGatePhase.authenticated ||
    AuthGatePhase.unauthenticated ||
    AuthGatePhase.failure => false,
  };
}
