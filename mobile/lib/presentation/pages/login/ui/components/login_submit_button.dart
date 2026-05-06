import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';

/// ログイン画面の送信 CTA です。
class LoginSubmitButton extends StatelessWidget {
  const LoginSubmitButton({
    required this.label,
    required this.height,
    required this.enabled,
    required this.isLoading,
    required this.onPressed,
    super.key,
  });

  final String label;
  final double height;
  final bool enabled;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading || !enabled ? null : onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(colors.loginButton),
          foregroundColor: WidgetStateProperty.all(Colors.white),
          elevation: WidgetStateProperty.all(0),
          shadowColor: WidgetStateProperty.all(Colors.transparent),
          overlayColor: WidgetStateProperty.all(
            Colors.white.withValues(alpha: 0.08),
          ),
          padding: WidgetStateProperty.all(EdgeInsets.zero),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          ),
          textStyle: WidgetStateProperty.all(
            const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 28 / 18,
            ),
          ),
          minimumSize: WidgetStateProperty.all(Size(double.infinity, height)),
          maximumSize: WidgetStateProperty.all(Size(double.infinity, height)),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: isLoading
              ? const _LoginButtonLoadingIndicator(
                  key: ValueKey('login_button_loading'),
                )
              : Text(key: const ValueKey('login_button_label'), label),
        ),
      ),
    );
  }
}

class _LoginButtonLoadingIndicator extends StatelessWidget {
  const _LoginButtonLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 28,
      child: CircularProgressIndicator(
        strokeWidth: 3.5,
        strokeCap: StrokeCap.round,
        valueColor: AlwaysStoppedAnimation(Colors.white),
        backgroundColor: Color(0x42FFFFFF),
      ),
    );
  }
}
