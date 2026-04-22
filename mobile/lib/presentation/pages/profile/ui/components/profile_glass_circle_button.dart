import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';

class ProfileGlassCircleButton extends StatelessWidget {
  const ProfileGlassCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return _BlurredCircle(
      size: 48,
      borderColor: colors.onBrandPrimary.withValues(alpha: 0.12),
      backgroundColor: colors.heading.withValues(alpha: 0.16),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: colors.onBrandPrimary, size: 20),
        splashRadius: 22,
      ),
    );
  }
}

class _BlurredCircle extends StatelessWidget {
  const _BlurredCircle({
    required this.size,
    required this.child,
    this.borderColor,
    this.backgroundColor,
  });

  final double size;
  final Widget child;
  final Color? borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color:
                backgroundColor ??
                colors.backgroundBase.withValues(alpha: 0.16),
            border: Border.all(
              color:
                  borderColor ?? colors.onBrandPrimary.withValues(alpha: 0.14),
            ),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
