import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/login/extension/login_page_phase_ui_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_state.dart';
import 'package:meshica_mobile_app/presentation/pages/login/ui/components/login_email_field.dart';
import 'package:meshica_mobile_app/presentation/pages/login/ui/components/login_form_header.dart';
import 'package:meshica_mobile_app/presentation/pages/login/ui/components/login_messages.dart';
import 'package:meshica_mobile_app/presentation/pages/login/ui/components/login_submit_button.dart';

/// ログイン画面の見出し、説明、入力欄、CTA をまとめるフォーム領域です。
class LoginForm extends StatelessWidget {
  const LoginForm({
    required this.pageState,
    required this.emailController,
    required this.canSubmit,
    required this.horizontalPadding,
    required this.topPadding,
    required this.descriptionToFieldSpacing,
    required this.fieldToButtonSpacing,
    required this.fieldHeight,
    required this.buttonHeight,
    required this.onEmailChanged,
    required this.onEmailSubmitted,
    required this.onSubmitPressed,
    super.key,
  });

  final LoginPageState pageState;
  final TextEditingController emailController;
  final bool canSubmit;
  final double horizontalPadding;
  final double topPadding;
  final double descriptionToFieldSpacing;
  final double fieldToButtonSpacing;
  final double fieldHeight;
  final double buttonHeight;
  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onEmailSubmitted;
  final VoidCallback onSubmitPressed;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom + 32;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            topPadding,
            horizontalPadding,
            bottomPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const LoginFormHeader(),
              SizedBox(height: descriptionToFieldSpacing),
              LoginEmailField(
                controller: emailController,
                pageState: pageState,
                height: fieldHeight,
                onChanged: onEmailChanged,
                onSubmitted: onEmailSubmitted,
              ),
              if (pageState.hasAuthenticationFailure) ...[
                const SizedBox(height: 16),
                const LoginFailureMessage(),
              ],
              SizedBox(height: fieldToButtonSpacing),
              LoginSubmitButton(
                label: context.t.login.cta,
                height: buttonHeight,
                enabled: canSubmit,
                isLoading: pageState.isBusy,
                onPressed: onSubmitPressed,
              ),
              if (pageState.phase.statusMessage(context)
                  case final statusMessage?) ...[
                const SizedBox(height: 14),
                LoginStatusMessage(message: statusMessage),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
