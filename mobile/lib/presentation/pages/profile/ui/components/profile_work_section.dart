import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

class ProfileWorkSection extends StatelessWidget {
  const ProfileWorkSection({super.key, required this.organizationName});

  final String organizationName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Container(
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
            context.t.profile.workInfo,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onBrandPrimary.withValues(alpha: 0.6),
              fontSize: 11,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(height: 16),
          _WorkInfoTile(organizationName: organizationName),
        ],
      ),
    );
  }
}

class _WorkInfoTile extends StatelessWidget {
  const _WorkInfoTile({required this.organizationName});

  final String organizationName;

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
              context.t.profile.organization,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onBrandPrimary.withValues(alpha: 0.54),
                fontSize: 11,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              organizationName,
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

class _BlurredCircle extends StatelessWidget {
  const _BlurredCircle({required this.size, required this.child});

  final double size;
  final Widget child;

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
            color: colors.backgroundBase.withValues(alpha: 0.16),
            border: Border.all(
              color: colors.onBrandPrimary.withValues(alpha: 0.14),
            ),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
