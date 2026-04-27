import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/app_text_field.dart';
import 'package:meshica_mobile_app/presentation/components/circular_icon_badge.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';
import 'package:meshica_mobile_app/presentation/pages/login/extension/login_page_phase_ui_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';
import 'package:meshica_mobile_app/presentation/shared/validation/login_email_validator.dart';

/// ログイン導線の初期画面を構成し、入力欄と CTA を表示するページです。
class LoginPage extends HookConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final pageState = ref.watch(loginPageControllerProvider);
    final emailController = useTextEditingController();
    useListenable(emailController);
    final canSubmit =
        emailController.text.trim().isNotEmpty && !pageState.isBusy;

    ref.listen(loginPageControllerProvider, (previous, next) {
      if (previous?.phase == LoginPagePhase.success ||
          next.phase != LoginPagePhase.success) {
        return;
      }
      if (!context.mounted) {
        return;
      }

      const HomeTabRoute().go(context);
    });

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: MeshicaGradientBackground(
        child: Stack(
          children: [
            Positioned(
              top: -80,
              left: -40,
              child: AmbientGlow(
                size: 220,
                color: colors.heroGlow.withValues(alpha: 0.16),
              ),
            ),
            Positioned(
              top: 180,
              right: -90,
              child: AmbientGlow(
                size: 240,
                color: colors.heroGlow.withValues(alpha: 0.16),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final metrics = _LoginPageLayoutMetrics.fromHeight(
                    constraints.maxHeight,
                  );

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: IntrinsicHeight(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(height: metrics.edgePadding),
                                  const Spacer(),
                                  const _Logo(),
                                  if (metrics.showHero) ...[
                                    SizedBox(height: metrics.logoToHeroSpacing),
                                    _HeroSection(
                                      artworkSize: metrics.heroSize,
                                      artworkBorderWidth:
                                          metrics.heroBorderWidth,
                                      badgeSize: metrics.badgeSize,
                                      badgeRightInset: metrics.badgeRightInset,
                                      badgeBottomInset:
                                          metrics.badgeBottomInset,
                                    ),
                                    SizedBox(
                                      height: metrics.heroToHeadingSpacing,
                                    ),
                                  ] else ...[
                                    SizedBox(
                                      height: metrics.logoToHeadingSpacing,
                                    ),
                                  ],
                                  _Heading(fontSize: metrics.headingFontSize),
                                  SizedBox(
                                    height: metrics.headingToFieldSpacing,
                                  ),
                                  _EmailField(
                                    controller: emailController,
                                    pageState: pageState,
                                    height: metrics.fieldHeight,
                                    onChanged: ref
                                        .read(
                                          loginPageControllerProvider.notifier,
                                        )
                                        .updateEmail,
                                    onSubmitted: (_) => _submitLogin(
                                      ref,
                                      emailController.text,
                                    ),
                                  ),
                                  if (pageState.hasAuthenticationFailure) ...[
                                    const SizedBox(height: 16),
                                    const _LoginFailureMessage(),
                                  ],
                                  SizedBox(
                                    height: metrics.fieldToButtonSpacing,
                                  ),
                                  PrimaryButton(
                                    label: context.t.login.cta,
                                    height: metrics.buttonHeight,
                                    enabled: canSubmit,
                                    isLoading: pageState.isBusy,
                                    onPressed: () => _submitLogin(
                                      ref,
                                      emailController.text,
                                    ),
                                  ),
                                  if (pageState.phase.statusMessage(context)
                                      case final statusMessage?) ...[
                                    const SizedBox(height: 14),
                                    _LoginStatusMessage(message: statusMessage),
                                  ],
                                  const Spacer(),
                                  SizedBox(height: metrics.edgePadding),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _submitLogin(WidgetRef ref, String email) async {
  final controller = ref.read(loginPageControllerProvider.notifier);
  controller.updateEmail(email);
  await controller.submit();
}

class _LoginFailureMessage extends StatelessWidget {
  const _LoginFailureMessage();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.errorPlateSurface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.statusDangerForeground.withValues(alpha: 0.16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: colors.statusDangerForeground,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.t.login.failureMessage,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.heading,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginStatusMessage extends StatelessWidget {
  const _LoginStatusMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Text(
      message,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: colors.heading.withValues(alpha: 0.72),
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
    );
  }
}

String? _resolveValidationError(LoginPageState pageState) {
  final validationResult = pageState.validationResult;
  if (validationResult == null) {
    return null;
  }

  return resolveLoginEmailValidationMessage(validationResult);
}

/// メールアドレス入力欄の見た目と入力設定をまとめたフィールドです。
class _EmailField extends StatelessWidget {
  const _EmailField({
    required this.controller,
    required this.pageState,
    required this.height,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final LoginPageState pageState;
  final double height;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      height: height,
      hintText: context.t.login.emailHint,
      prefixIcon: const Icon(Icons.mail_outline_rounded),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      enabled: !pageState.isBusy,
      errorText: _resolveValidationError(pageState),
      onChanged: onChanged,
      onSubmitted: pageState.canSubmit ? onSubmitted : null,
    );
  }
}

/// ブランド名を画面上部に表示するロゴテキストです。
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        context.t.common.brandName,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// ヒーロー画像とアクセントバッジをまとめて表示するセクションです。
class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.artworkSize,
    required this.artworkBorderWidth,
    required this.badgeSize,
    required this.badgeRightInset,
    required this.badgeBottomInset,
  });

  final double artworkSize;
  final double artworkBorderWidth;
  final double badgeSize;
  final double badgeRightInset;
  final double badgeBottomInset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _DishArtwork(size: artworkSize, borderWidth: artworkBorderWidth),
          Positioned(
            right: badgeRightInset,
            bottom: badgeBottomInset,
            child: _UtensilBadge(size: badgeSize),
          ),
        ],
      ),
    );
  }
}

/// 円形の料理ビジュアルを描画するアートワークです。
class _DishArtwork extends StatelessWidget {
  const _DishArtwork({required this.size, required this.borderWidth});

  static const _imageAssetPath = 'assets/images/pasta.jpg';

  final double size;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: colors.heading.withValues(alpha: 0.08),
            blurRadius: size * 0.14,
            offset: Offset(0, size * 0.085),
          ),
        ],
        gradient: RadialGradient(
          center: const Alignment(0, -0.2),
          radius: 0.85,
          colors: [colors.heroHaloInner, colors.heroHaloMiddle, Colors.white],
          stops: const [0, 0.72, 1],
        ),
        border: Border.all(color: colors.surfaceBorder, width: borderWidth),
      ),
      child: ClipOval(child: Image.asset(_imageAssetPath, fit: BoxFit.cover)),
    );
  }
}

/// ヒーロー画像に重ねる食事アイコンのアクセントバッジです。
class _UtensilBadge extends StatelessWidget {
  const _UtensilBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CircularIconBadge(
      icon: Icons.restaurant_rounded,
      color: context.appColors.accent,
      size: size,
    );
  }
}

/// 画面中央のキャッチコピーを表示する見出しです。
class _Heading extends StatelessWidget {
  const _Heading({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      context.t.login.heading,
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.headlineLarge?.copyWith(fontSize: fontSize),
    );
  }
}

/// 画面高に応じてログイン画面全体のサイズと余白を決めるレイアウト設定です。
class _LoginPageLayoutMetrics {
  const _LoginPageLayoutMetrics({
    required this.edgePadding,
    required this.logoToHeroSpacing,
    required this.logoToHeadingSpacing,
    required this.heroToHeadingSpacing,
    required this.headingToFieldSpacing,
    required this.fieldToButtonSpacing,
    required this.heroSize,
    required this.heroBorderWidth,
    required this.badgeSize,
    required this.badgeRightInset,
    required this.badgeBottomInset,
    required this.headingFontSize,
    required this.fieldHeight,
    required this.buttonHeight,
    required this.showHero,
  });

  factory _LoginPageLayoutMetrics.fromHeight(double availableHeight) {
    final compactness = _compactness(
      availableHeight: availableHeight,
      regularHeight: 780,
      compactHeight: 560,
    );
    final extremeCompactness = _compactness(
      availableHeight: availableHeight,
      regularHeight: 620,
      compactHeight: 440,
    );
    final showHero = availableHeight >= 420;
    final heroBaseSize = _lerp(280, 184, compactness);

    return _LoginPageLayoutMetrics(
      edgePadding: _lerp(24, 12, compactness),
      logoToHeroSpacing: _lerp(52, 18, compactness),
      logoToHeadingSpacing: _lerp(44, 18, compactness),
      heroToHeadingSpacing: _lerp(56, 20, compactness),
      headingToFieldSpacing: _lerp(40, 18, compactness),
      fieldToButtonSpacing: _lerp(20, 14, compactness),
      heroSize: _lerp(heroBaseSize, 108, extremeCompactness),
      heroBorderWidth: _lerp(12, 7, compactness),
      badgeSize: _lerp(54, 40, compactness),
      badgeRightInset: _lerp(-4, 2, compactness),
      badgeBottomInset: _lerp(8, 2, compactness),
      headingFontSize: _lerp(36, 30, compactness),
      fieldHeight: _lerp(64, 56, compactness),
      buttonHeight: _lerp(64, 56, compactness),
      showHero: showHero,
    );
  }

  final double edgePadding;
  final double logoToHeroSpacing;
  final double logoToHeadingSpacing;
  final double heroToHeadingSpacing;
  final double headingToFieldSpacing;
  final double fieldToButtonSpacing;
  final double heroSize;
  final double heroBorderWidth;
  final double badgeSize;
  final double badgeRightInset;
  final double badgeBottomInset;
  final double headingFontSize;
  final double fieldHeight;
  final double buttonHeight;
  final bool showHero;

  static double _compactness({
    required double availableHeight,
    required double regularHeight,
    required double compactHeight,
  }) {
    if (availableHeight >= regularHeight) {
      return 0;
    }
    if (availableHeight <= compactHeight) {
      return 1;
    }

    return (regularHeight - availableHeight) / (regularHeight - compactHeight);
  }

  static double _lerp(double begin, double end, double t) {
    return lerpDouble(begin, end, t)!;
  }
}
