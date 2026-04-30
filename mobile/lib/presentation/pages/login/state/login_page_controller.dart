import 'package:meshica_mobile_app/domain/model/auth_identity.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/validation/login_email_validator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'login_page_controller.g.dart';

/// ログイン画面の入力状態と Cognito Hosted UI 認証 flow を扱う controller です。
@riverpod
class LoginPageController extends _$LoginPageController {
  @override
  LoginPageState build() {
    return const LoginPageState();
  }

  /// メールアドレス入力を state に反映し、失敗表示を通常状態へ戻します。
  void updateEmail(String email) {
    if (state.isBusy) {
      return;
    }

    state = state.copyWith(
      email: email,
      phase: LoginPagePhase.idle,
      validationResult: null,
      failure: null,
      result: null,
    );
  }

  /// メールアドレス検証から認可 URL 起動、callback 完了までを実行します。
  Future<LoginResult?> submit() async {
    if (state.isBusy) {
      return null;
    }

    final rawEmail = state.email;
    state = state.copyWith(
      email: rawEmail,
      phase: LoginPagePhase.validating,
      validationResult: null,
      failure: null,
      result: null,
    );
    final validationResult = LoginEmailValidator.validate(rawEmail);
    if (validationResult != null) {
      state = state.copyWith(
        email: rawEmail,
        phase: LoginPagePhase.failure,
        validationResult: validationResult,
        failure: null,
        result: null,
      );
      return null;
    }

    try {
      state = state.copyWith(email: rawEmail, phase: LoginPagePhase.starting);
      // Hosted UI を開く前に、backend から認可 URL の土台を取得します。
      final request = await ref
          .read(startLoginUseCaseProvider)
          .execute(email: rawEmail.trim());
      if (!ref.mounted) {
        return null;
      }

      state = state.copyWith(
        email: rawEmail,
        phase: LoginPagePhase.redirecting,
      );
      // システムブラウザで認証し、アプリへ戻ってきた callback URL を受け取ります。
      final callbackUrl = await ref
          .read(requestLoginAuthorizationUseCaseProvider)
          .execute(request);
      if (!ref.mounted) {
        return null;
      }

      state = state.copyWith(
        email: rawEmail,
        phase: LoginPagePhase.completing,
      );
      // callback 検証、token 交換、identity 同期を完了して session を作ります。
      final result = await ref
          .read(completeLoginUseCaseProvider)
          .execute(callbackUrl);
      if (!ref.mounted) {
        return null;
      }

      ref
          .read(authSessionControllerProvider.notifier)
          .setSession(result.session);
      state = state.copyWith(
        email: rawEmail,
        phase: LoginPagePhase.success,
        validationResult: null,
        failure: null,
        result: result,
      );
      return result;
    } on Exception catch (error) {
      if (!ref.mounted) {
        return null;
      }

      state = state.copyWith(
        email: rawEmail,
        phase: LoginPagePhase.failure,
        validationResult: null,
        failure: error,
        result: null,
      );
      return null;
    }
  }
}
