import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.isLoading = false,
    this.height = 64,
    super.key,
  }) : icon = null;

  const PrimaryButton.icon({
    required this.label,
    required IconData this.icon,
    required this.onPressed,
    this.enabled = true,
    this.isLoading = false,
    this.height = 64,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool enabled;
  final bool isLoading;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading || !enabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: Size(double.infinity, height),
          maximumSize: Size(double.infinity, height),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: isLoading
              ? const _PrimaryButtonLoadingIndicator(
                  key: ValueKey('primary_button_loading'),
                )
              : _PrimaryButtonLabel(
                  key: const ValueKey('primary_button_label'),
                  label: label,
                  icon: icon,
                ),
        ),
      ),
    );
  }
}

class _PrimaryButtonLabel extends StatelessWidget {
  const _PrimaryButtonLabel({
    required this.label,
    required this.icon,
    super.key,
  });

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (icon == null) {
      return Text(label);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: 22), const SizedBox(width: 8), Text(label)],
    );
  }
}

class _PrimaryButtonLoadingIndicator extends StatelessWidget {
  const _PrimaryButtonLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox.square(
      dimension: 32,
      child: CircularProgressIndicator(
        strokeWidth: 4,
        strokeCap: StrokeCap.round,
        valueColor: AlwaysStoppedAnimation(
          colors.onBrandPrimary.withValues(alpha: 0.96),
        ),
        backgroundColor: colors.onBrandPrimary.withValues(alpha: 0.28),
      ),
    );
  }
}

// Previews

class _PrimaryButtonPreviewFrame extends StatelessWidget {
  const _PrimaryButtonPreviewFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(width: 278, child: child),
        ),
      ),
    );
  }
}

@Preview(name: 'Primary Button')
Widget primaryButtonPreview() {
  return _PrimaryButtonPreviewFrame(
    child: PrimaryButton(label: t.common.next, onPressed: _previewNoop),
  );
}

@Preview(name: 'Primary Button Loading')
Widget primaryButtonLoadingPreview() {
  return _PrimaryButtonPreviewFrame(
    child: PrimaryButton(
      label: t.preview.primaryButton.continueLabel,
      onPressed: _previewNoop,
      isLoading: true,
    ),
  );
}

void _previewNoop() {}
