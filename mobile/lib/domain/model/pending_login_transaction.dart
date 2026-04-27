import 'package:freezed_annotation/freezed_annotation.dart';

part 'pending_login_transaction.freezed.dart';

/// Cognito callback を検証して token exchange へ進むまでの一時的なログイン取引です。
@freezed
abstract class PendingLoginTransaction with _$PendingLoginTransaction {
  const PendingLoginTransaction._();

  /// [state] と [codeVerifier] はログイン完了、キャンセル、失敗のいずれでも破棄します。
  const factory PendingLoginTransaction({
    required String state,
    required String codeVerifier,
    required Uri authorizationEndpoint,
    required Uri tokenEndpoint,
    required String clientId,
    required Uri redirectUri,
  }) = _PendingLoginTransaction;
}
