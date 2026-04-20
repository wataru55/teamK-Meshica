import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.userId, this.canEdit = true});

  static const _heroImagePath = 'assets/images/abematowers.jpg';
  final String? userId;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_heroImagePath, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.08),
                  Colors.black.withValues(alpha: 0.24),
                  Colors.black.withValues(alpha: 0.78),
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          Positioned(
            top: 140,
            left: -60,
            child: AmbientGlow(
              size: 220,
              color: colors.heroGlow.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            right: -48,
            bottom: 180,
            child: AmbientGlow(
              size: 180,
              color: colors.brandPrimary.withValues(alpha: 0.14),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      canPop
                          ? _GlassCircleButton(
                              icon: Icons.arrow_back_rounded,
                              onPressed: () => Navigator.maybePop(context),
                            )
                          : const SizedBox(width: 48, height: 48),
                      canEdit
                          ? _GlassCircleButton(
                              icon: Icons.edit_outlined,
                              onPressed: () {
                                const ProfileEditRoute().push<void>(context);
                              },
                            )
                          : const SizedBox(width: 48, height: 48),
                    ],
                  ),
                  const Spacer(),
                  _ProfileOverlay(userId: userId),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileOverlay extends StatelessWidget {
  const _ProfileOverlay({required this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final userName = userId == null ? '高橋 和' : 'ユーザー $userId';
    final accountName = userId == null ? '@S29606' : '@$userId';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.heading.withValues(alpha: 0),
            colors.heading.withValues(alpha: 0.12),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            userName,
            style: theme.textTheme.headlineLarge?.copyWith(
              color: colors.onBrandPrimary,
              fontSize: 40,
              height: 1.1,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            accountName,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onBrandPrimary.withValues(alpha: 0.82),
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Text(
              '美味しいランチを求めて街を歩くのが趣味です。\n'
              '和食とエスニック料理が特に好きです。新しい味に出会えるのを楽しみにしています。',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onBrandPrimary.withValues(alpha: 0.94),
                fontSize: 15,
                height: 1.65,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 24),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colors.onBrandPrimary.withValues(alpha: 0.18),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '勤務情報',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onBrandPrimary.withValues(alpha: 0.6),
                    fontSize: 11,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 16),
                const _WorkInfoTile(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkInfoTile extends StatelessWidget {
  const _WorkInfoTile();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _BlurredCircle(
          size: 40,
          child: Icon(
            Icons.apartment_outlined,
            size: 20,
            color: colors.onBrandPrimary.withValues(alpha: 0.9),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '所属',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onBrandPrimary.withValues(alpha: 0.54),
                fontSize: 11,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'CyberAgent -> SGE',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onBrandPrimary,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({required this.icon, required this.onPressed});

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
