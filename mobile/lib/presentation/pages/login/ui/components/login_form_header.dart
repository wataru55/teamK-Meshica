import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

/// ログインフォーム上部の歓迎コピーと認証説明を表示します。
class LoginFormHeader extends StatelessWidget {
  const LoginFormHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Heading(),
        SizedBox(height: 8),
        _AuthDescription(),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final headingStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: colors.loginHeading,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 40 / 20,
    );

    return SizedBox(
      height: 40,
      child: Center(
        child: Text(
          context.t.login.heading,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style:
              headingStyle ??
              TextStyle(
                color: colors.loginHeading,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                height: 40 / 20,
              ),
        ),
      ),
    );
  }
}

class _AuthDescription extends StatelessWidget {
  const _AuthDescription();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final descriptionStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: colors.loginHeading.withValues(alpha: 0.62),
      fontSize: 13,
      fontWeight: FontWeight.w600,
      height: 1.4,
    );

    return Text(
      context.t.login.authDescription,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style:
          descriptionStyle ??
          TextStyle(
            color: colors.loginHeading.withValues(alpha: 0.62),
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
    );
  }
}
