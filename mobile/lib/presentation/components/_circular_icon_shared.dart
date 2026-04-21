import 'dart:math' as math;

import 'package:flutter/material.dart';

const kCircularIconReferenceSize = 48.0;

/// 円形アイコン系コンポーネントに共通の外枠と影を描画する土台。
///
/// Figma の 48px 基準で定義した影を、任意サイズでも同じ比率に保つ。
class CircularIconFrame extends StatelessWidget {
  const CircularIconFrame({
    required this.size,
    required this.shadowColor,
    required this.child,
    super.key,
  });

  final double size;
  final Color shadowColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: _scaleCircularIconFromFigma(size, 15),
              spreadRadius: _scaleCircularIconFromFigma(size, -3),
              offset: Offset(0, _scaleCircularIconFromFigma(size, 10)),
            ),
            BoxShadow(
              color: shadowColor,
              blurRadius: _scaleCircularIconFromFigma(size, 6),
              spreadRadius: _scaleCircularIconFromFigma(size, -4),
              offset: Offset(0, _scaleCircularIconFromFigma(size, 4)),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// 円形コンポーネント中央のアイコンサイズを共通比率で描画する部品。
///
/// 最小サイズを持たせて、小さいボタンでも視認性が落ちすぎないようにする。
class CircularIconGlyph extends StatelessWidget {
  const CircularIconGlyph({
    required this.icon,
    required this.size,
    required this.color,
    super.key,
  });

  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        icon,
        size: math.max(16.0, _scaleCircularIconFromFigma(size, 19)),
        color: color,
      ),
    );
  }
}

/// Widget Preview 用に円形アイコン単体を見やすく表示する背景付きフレーム。
class CircularIconPreviewFrame extends StatelessWidget {
  const CircularIconPreviewFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colorScheme.surface, colorScheme.surfaceContainerLowest],
          ),
        ),
        child: Center(child: child),
      ),
    );
  }
}

double _scaleCircularIconFromFigma(double size, double value) {
  return size * (value / kCircularIconReferenceSize);
}
