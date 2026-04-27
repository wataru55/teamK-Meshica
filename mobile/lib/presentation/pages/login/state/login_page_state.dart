import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/auth_identity.dart';
import 'package:meshica_mobile_app/presentation/shared/validation/login_email_validator.dart';

part 'login_page_state.freezed.dart';

/// `LoginPage` が扱う表示・処理フェーズです。
enum LoginPagePhase {
  /// 初期表示、または入力待ちの状態です。
  idle,

  /// ログイン CTA 押下後にメールアドレス形式を検証している状態です。
  validating,

  /// 認可 URL を取得するためにログイン開始 API を呼び出している状態です。
  starting,

  /// システムブラウザで Hosted UI を開き、callback を待っている状態です。
  redirecting,

  /// callback 検証、token 交換、identity 同期を完了している状態です。
  completing,

  /// 認証が完了し、認証後導線へ遷移できる状態です。
  success,

  /// 入力検証または認証 flow が失敗し、再試行できる状態です。
  failure,
}

/// ログイン画面の入力値、処理フェーズ、失敗表示をまとめた state です。
@freezed
abstract class LoginPageState with _$LoginPageState {
  const LoginPageState._();

  const factory LoginPageState({
    @Default('') String email,
    @Default(LoginPagePhase.idle) LoginPagePhase phase,
    LoginEmailValidationResult? validationResult,
    Object? failure,
    LoginResult? result,
  }) = _LoginPageState;

  /// 操作を受け付けない処理中フェーズなら true を返します。
  bool get isBusy => switch (phase) {
    LoginPagePhase.validating ||
    LoginPagePhase.starting ||
    LoginPagePhase.redirecting ||
    LoginPagePhase.completing ||
    LoginPagePhase.success => true,
    LoginPagePhase.idle || LoginPagePhase.failure => false,
  };

  /// 入力済みかつ処理中でなければログイン CTA を押せます。
  bool get canSubmit => email.trim().isNotEmpty && !isBusy;

  /// 認証 flow 側の失敗で統一 failure 表示が必要なら true を返します。
  bool get hasAuthenticationFailure =>
      phase == LoginPagePhase.failure && validationResult == null;
}
