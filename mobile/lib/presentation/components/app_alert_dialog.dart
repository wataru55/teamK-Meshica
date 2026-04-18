import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';

/// Alert dialog 系コンポーネントの共通土台。
///
/// 枠・余白・タイトル/本文レイアウト・共通アクション部品をここに置き、
/// 個別のダイアログ種別は別ファイルで組み立てる。
Future<T?> showAlertDialog<T>({
  required BuildContext context,
  required Widget dialog,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (_) => dialog,
  );
}

class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({
    required this.title,
    required this.actions,
    this.message,
    this.leading,
    super.key,
  });

  final String title;
  final String? message;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final bodyText = theme.textTheme.bodyLarge ?? const TextStyle(fontSize: 16);

    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.backgroundTop,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4D212A).withValues(alpha: 0.06),
                blurRadius: 40,
                offset: const Offset(0, 24),
                spreadRadius: -4,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading!, const SizedBox(height: 24)],
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: bodyText.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                    color: colors.heading,
                  ),
                ),
                if (message?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 8),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: bodyText.copyWith(
                      height: 1.5,
                      color: colors.heading.withValues(alpha: 0.9),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AlertDialogStatusIcon extends StatelessWidget {
  const AlertDialogStatusIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: colors.statusDangerSurface,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.warning_amber_rounded,
        size: 36,
        color: colors.statusDangerForeground,
      ),
    );
  }
}

class AlertDialogSecondaryButton extends StatelessWidget {
  const AlertDialogSecondaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final labelStyle =
        Theme.of(context).textTheme.labelLarge ??
        const TextStyle(fontSize: 18, fontWeight: FontWeight.w800);

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.brandPrimary,
          backgroundColor: Colors.transparent,
          side: BorderSide(color: colors.brandPrimary.withValues(alpha: 0.2)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: labelStyle,
        ),
        child: Text(label),
      ),
    );
  }
}

class AppAlertDialogPreviewFrame extends StatelessWidget {
  const AppAlertDialogPreviewFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: ColoredBox(
        color: Colors.black.withValues(alpha: 0.4),
        child: Center(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}
