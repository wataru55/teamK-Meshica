import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';

class MeshicaGradientBackground extends StatelessWidget {
  const MeshicaGradientBackground({
    super.key,
    required this.child,
    this.topColor,
    this.middleColor,
    this.bottomColor,
  });

  final Widget child;
  final Color? topColor;
  final Color? middleColor;
  final Color? bottomColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            topColor ?? colors.backgroundTop,
            middleColor ?? colors.backgroundBase,
            bottomColor ?? colors.backgroundBottom,
          ],
        ),
      ),
      child: child,
    );
  }
}

class AmbientGlow extends StatelessWidget {
  const AmbientGlow({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [color, Colors.transparent]),
          ),
        ),
      ),
    );
  }
}
