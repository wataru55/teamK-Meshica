import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

enum AppSuccessSnackBarVariant {
  success,
  error,
}

/// 成功完了を伝える共通 SnackBar。
///
/// 非同期処理の成功時に、ブランドトーンを崩さず軽やかに完了を伝える。
/// `showAppSuccessSnackBar` から表示することを想定する。
class AppSuccessSnackBar extends StatelessWidget {
  const AppSuccessSnackBar({
    required this.message,
    this.icon,
    this.variant = AppSuccessSnackBarVariant.success,
    super.key,
  });

  final String message;
  final IconData? icon;
  final AppSuccessSnackBarVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final iconColor = switch (variant) {
      AppSuccessSnackBarVariant.success => colors.brandPrimary,
      AppSuccessSnackBarVariant.error => colors.statusDangerForeground,
    };
    final iconForegroundColor = switch (variant) {
      AppSuccessSnackBarVariant.success => colors.onBrandPrimary,
      AppSuccessSnackBarVariant.error => colors.statusDangerSurface,
    };
    final resolvedIcon =
        icon ??
        switch (variant) {
          AppSuccessSnackBarVariant.success => Icons.check_rounded,
          AppSuccessSnackBarVariant.error => Icons.warning_rounded,
        };
    final bodyText =
        Theme.of(context).textTheme.bodyLarge ??
        const TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: iconColor,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(resolvedIcon, size: 22, color: iconForegroundColor),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: bodyText.copyWith(color: colors.heading, height: 1.35),
          ),
        ),
      ],
    );
  }
}

SnackBar buildAppSuccessSnackBar(
  BuildContext context, {
  required String message,
  Duration duration = const Duration(seconds: 3),
  AppSuccessSnackBarVariant variant = AppSuccessSnackBarVariant.success,
}) {
  final colors = context.appColors;
  final borderColor = switch (variant) {
    AppSuccessSnackBarVariant.success => colors.brandPrimary,
    AppSuccessSnackBarVariant.error => colors.statusDangerForeground,
  };

  return SnackBar(
    content: AppSuccessSnackBar(message: message, variant: variant),
    duration: duration,
    behavior: SnackBarBehavior.floating,
    elevation: 0,
    dismissDirection: DismissDirection.horizontal,
    backgroundColor: colors.backgroundTop,
    margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(28),
      side: BorderSide(color: borderColor.withValues(alpha: 0.18)),
    ),
  );
}

void showAppSuccessSnackBar(
  BuildContext context, {
  required String message,
  Duration duration = const Duration(seconds: 3),
  AppSuccessSnackBarVariant variant = AppSuccessSnackBarVariant.success,
}) {
  final messenger = ScaffoldMessenger.of(context);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      buildAppSuccessSnackBar(
        context,
        message: message,
        duration: duration,
        variant: variant,
      ),
    );
}

// Previews

class _AppSuccessSnackBarPreviewFrame extends StatefulWidget {
  const _AppSuccessSnackBarPreviewFrame();

  @override
  State<_AppSuccessSnackBarPreviewFrame> createState() =>
      _AppSuccessSnackBarPreviewFrameState();
}

class _AppSuccessSnackBarPreviewFrameState
    extends State<_AppSuccessSnackBarPreviewFrame> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      showAppSuccessSnackBar(context, message: t.common.profileUpdated);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.backgroundTop, colors.backgroundBottom],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Text(
                  t.preview.appSuccessSnackBar.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'App Success SnackBar')
Widget appSuccessSnackBarPreview() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: const _AppSuccessSnackBarPreviewFrame(),
  );
}
