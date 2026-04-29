import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/_circular_icon_shared.dart';

/// Figma で選択した丸型のアイコンボタンを共通化したコンポーネント。
///
/// 背景色、サイズ、アイコンを差し替えられるようにしつつ、
/// 影やアイコン比率は Figma のバランスを保つ。
class CircularIconButton extends StatelessWidget {
  const CircularIconButton({
    required this.icon,
    this.enabled = true,
    this.onPressed,
    this.color,
    this.iconColor,
    this.size = kCircularIconReferenceSize,
    this.keepEnabledStyle = false,
    super.key,
  }) : assert(size > 0, 'size must be greater than 0');

  final IconData icon;
  final VoidCallback? onPressed;
  final bool enabled;
  final Color? color;
  final Color? iconColor;
  final double size;
  final bool keepEnabledStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isInteractive = enabled && onPressed != null;
    final usesEnabledVisualStyle = isInteractive || keepEnabledStyle;
    final resolvedColor = _resolveBackgroundColor(
      colors,
      usesEnabledVisualStyle,
    );
    final resolvedIconColor = _resolveIconColor(
      colors,
      usesEnabledVisualStyle,
    );
    final shadowColor = colors.heading.withValues(
      alpha: usesEnabledVisualStyle ? 0.10 : 0.04,
    );

    return Semantics(
      button: true,
      enabled: isInteractive,
      child: CircularIconFrame(
        size: size,
        shadowColor: shadowColor,
        child: Material(
          color: resolvedColor,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isInteractive ? onPressed : null,
            customBorder: const CircleBorder(),
            splashColor: resolvedIconColor.withValues(alpha: 0.10),
            highlightColor: resolvedIconColor.withValues(alpha: 0.06),
            child: CircularIconGlyph(
              icon: icon,
              size: size,
              color: resolvedIconColor,
            ),
          ),
        ),
      ),
    );
  }

  Color _resolveBackgroundColor(
    AppColorTokens colors,
    bool usesEnabledVisualStyle,
  ) {
    final baseColor = color ?? colors.brandPrimary;
    if (usesEnabledVisualStyle) {
      return baseColor;
    }

    return Color.lerp(baseColor, colors.surfaceMuted, 0.72) ??
        colors.surfaceMuted;
  }

  Color _resolveIconColor(
    AppColorTokens colors,
    bool usesEnabledVisualStyle,
  ) {
    final baseColor = iconColor ?? colors.onBrandPrimary;
    if (usesEnabledVisualStyle) {
      return baseColor;
    }

    return Color.lerp(baseColor, colors.fieldHint, 0.60) ?? colors.fieldHint;
  }
}

// Previews

@Preview(name: 'Circular Icon Button')
Widget circularIconButtonPreview() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: const CircularIconPreviewFrame(
      child: CircularIconButton(
        icon: Icons.arrow_forward_rounded,
        onPressed: _previewNoop,
      ),
    ),
  );
}

@Preview(name: 'Circular Icon Button Custom')
Widget circularIconButtonCustomPreview() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: CircularIconPreviewFrame(
      child: Builder(
        builder: (context) => CircularIconButton(
          icon: Icons.favorite_rounded,
          onPressed: _previewNoop,
          size: 56,
          color: context.appColors.accent,
        ),
      ),
    ),
  );
}

void _previewNoop() {}
