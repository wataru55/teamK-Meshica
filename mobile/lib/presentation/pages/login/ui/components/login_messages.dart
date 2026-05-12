import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

/// ログイン認証 flow の失敗メッセージを表示します。
class LoginFailureMessage extends StatelessWidget {
  const LoginFailureMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.errorPlateSurface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.statusDangerForeground.withValues(alpha: 0.16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: colors.statusDangerForeground,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.t.login.failureMessage,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.heading,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ログイン処理中の補助ステータスメッセージを表示します。
class LoginStatusMessage extends StatelessWidget {
  const LoginStatusMessage({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Text(
      message,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: colors.heading.withValues(alpha: 0.72),
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
    );
  }
}
