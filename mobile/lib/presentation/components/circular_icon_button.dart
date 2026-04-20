import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';

/// Figma で選択した丸型のアイコンボタンを共通化したコンポーネント。
///
/// 背景色、サイズ、アイコンを差し替えられるようにしつつ、
/// 影やアイコン比率は Figma のバランスを保つ。
class CircularIconButton extends StatelessWidget {
  const CircularIconButton({
    required this.icon,
    required this.onPressed,
    this.color,
    this.iconColor,
    this.size = _figmaReferenceSize,
    super.key,
  }) : assert(size > 0, 'size must be greater than 0');

  static const _figmaReferenceSize = 48.0;

  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedColor = color ?? colors.brandPrimary;
    final resolvedIconColor = iconColor ?? colors.onBrandPrimary;

    return Semantics(
      button: true,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: _scaleFromFigma(15),
                spreadRadius: _scaleFromFigma(-3),
                offset: Offset(0, _scaleFromFigma(10)),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: _scaleFromFigma(6),
                spreadRadius: _scaleFromFigma(-4),
                offset: Offset(0, _scaleFromFigma(4)),
              ),
            ],
          ),
          child: Material(
            color: resolvedColor,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              splashColor: resolvedIconColor.withValues(alpha: 0.10),
              highlightColor: resolvedIconColor.withValues(alpha: 0.06),
              child: Center(
                child: Icon(
                  icon,
                  size: math.max(16.0, _scaleFromFigma(19)),
                  color: resolvedIconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _scaleFromFigma(double value) {
    return size * (value / _figmaReferenceSize);
  }
}

// Previews

class _CircularIconButtonPreviewFrame extends StatelessWidget {
  const _CircularIconButtonPreviewFrame({required this.child});

  final Widget child;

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
        child: Center(child: child),
      ),
    );
  }
}

@Preview(name: 'Circular Icon Button')
Widget circularIconButtonPreview() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: const _CircularIconButtonPreviewFrame(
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
    home: const _CircularIconButtonPreviewFrame(
      child: CircularIconButton(
        icon: Icons.favorite_rounded,
        onPressed: _previewNoop,
        size: 56,
        color: Color(0xFFC96F4A),
      ),
    ),
  );
}

void _previewNoop() {}
