import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/validation/login_email_validator.dart';

/// ログイン画面のメールアドレス入力欄です。
class LoginEmailField extends StatelessWidget {
  const LoginEmailField({
    required this.controller,
    required this.pageState,
    required this.height,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final LoginPageState pageState;
  final double height;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  static const _baseHeight = 64.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final errorText = _resolveValidationError(pageState);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          child: TextField(
            controller: controller,
            enabled: !pageState.isBusy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            maxLines: 1,
            autocorrect: false,
            enableSuggestions: false,
            style: TextStyle(
              color: colors.loginFieldText,
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
            cursorColor: colors.loginButton,
            cursorHeight: _scaleFromBase(18),
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              hintText: context.t.login.emailHint,
              hintStyle: TextStyle(
                color: colors.loginFieldText.withValues(alpha: 0.5),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              filled: true,
              fillColor: colors.loginFieldFill,
              contentPadding: EdgeInsets.only(
                top: _scaleFromBase(20),
                right: _scaleFromBase(24),
                bottom: _scaleFromBase(20),
              ),
              prefixIcon: Padding(
                padding: EdgeInsets.only(
                  left: _scaleFromBase(24),
                  right: _scaleFromBase(12),
                ),
                child: const Icon(Icons.mail_outline_rounded, size: 22),
              ),
              prefixIconColor: colors.loginFieldIcon,
              prefixIconConstraints: BoxConstraints(
                minWidth: _scaleFromBase(56),
                minHeight: height,
              ),
              border: _inputBorder(BorderSide.none),
              enabledBorder: _inputBorder(BorderSide.none),
              disabledBorder: _inputBorder(BorderSide.none),
              focusedBorder: _inputBorder(
                BorderSide(color: colors.loginButton),
              ),
            ),
            onChanged: onChanged,
            onSubmitted: pageState.canSubmit ? onSubmitted : null,
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              errorText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.appColors.statusDangerForeground,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ],
    );
  }

  OutlineInputBorder _inputBorder(BorderSide borderSide) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: borderSide,
    );
  }

  double _scaleFromBase(double value) {
    return height * (value / _baseHeight);
  }
}

String? _resolveValidationError(LoginPageState pageState) {
  final validationResult = pageState.validationResult;
  if (validationResult == null) {
    return null;
  }

  return resolveLoginEmailValidationMessage(validationResult);
}
