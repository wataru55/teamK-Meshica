import 'package:flutter/material.dart';

/// 画面サイズに応じてログイン画面全体のサイズと余白を決める設定です。
final class LoginPageLayoutMetrics {
  const LoginPageLayoutMetrics({
    required this.heroHeight,
    required this.horizontalPadding,
    required this.formTopPadding,
    required this.descriptionToFieldSpacing,
    required this.fieldToButtonSpacing,
    required this.fieldHeight,
    required this.buttonHeight,
  });

  factory LoginPageLayoutMetrics.fromConstraints(BoxConstraints constraints) {
    final viewportWidth = constraints.maxWidth;
    final viewportHeight = constraints.maxHeight;
    final widthBasedHeroHeight = viewportWidth * (486.19 / 390);
    final minHeroHeight = viewportHeight < 600 ? viewportHeight * 0.46 : 360.0;
    final maxHeroHeight = viewportHeight * 0.58;
    final effectiveMaxHeroHeight = maxHeroHeight < minHeroHeight
        ? minHeroHeight
        : maxHeroHeight;
    final heroHeight = widthBasedHeroHeight.clamp(
      minHeroHeight,
      effectiveMaxHeroHeight,
    );
    final isCompact = viewportHeight < 700;

    return LoginPageLayoutMetrics(
      heroHeight: heroHeight.toDouble(),
      horizontalPadding: viewportWidth < 360 ? 24 : 32,
      formTopPadding: isCompact ? 10 : 20,
      descriptionToFieldSpacing: isCompact ? 22 : 28,
      fieldToButtonSpacing: 16,
      fieldHeight: isCompact ? 58 : 64,
      buttonHeight: isCompact ? 58 : 64,
    );
  }

  final double heroHeight;
  final double horizontalPadding;
  final double formTopPadding;
  final double descriptionToFieldSpacing;
  final double fieldToButtonSpacing;
  final double fieldHeight;
  final double buttonHeight;
}
