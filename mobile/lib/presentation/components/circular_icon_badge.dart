import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/_circular_icon_shared.dart';

/// 丸型アイコンの非操作用 UI コンポーネント。
class CircularIconBadge extends StatelessWidget {
  const CircularIconBadge({
    required this.icon,
    this.color,
    this.iconColor,
    this.size = kCircularIconReferenceSize,
    super.key,
  }) : assert(size > 0, 'size must be greater than 0');

  final IconData icon;
  final Color? color;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final resolvedColor = color ?? colorScheme.primary;
    final resolvedIconColor = iconColor ?? colorScheme.onPrimary;
    final shadowColor = colorScheme.onSurface.withValues(alpha: 0.04);

    return ExcludeSemantics(
      child: CircularIconFrame(
        size: size,
        shadowColor: shadowColor,
        child: Material(
          color: resolvedColor,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: CircularIconGlyph(
            icon: icon,
            size: size,
            color: resolvedIconColor,
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Circular Icon Badge')
Widget circularIconBadgePreview() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: CircularIconPreviewFrame(
      child: Builder(
        builder: (context) => CircularIconBadge(
          icon: Icons.restaurant_rounded,
          size: 54,
          color: Theme.of(context).colorScheme.secondary,
        ),
      ),
    ),
  );
}
