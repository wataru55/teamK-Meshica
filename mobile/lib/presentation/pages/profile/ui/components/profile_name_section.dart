import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

import '../../extension/profile_ui_ex.dart';

class ProfileNameSection extends StatelessWidget {
  const ProfileNameSection({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          profile.name,
          style: theme.textTheme.headlineLarge?.copyWith(
            color: colors.onBrandPrimary,
            fontSize: 40,
            height: 1.1,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          profile.formattedUserId,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onBrandPrimary.withValues(alpha: 0.82),
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 384),
          child: Text(
            profile.formattedBio,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onBrandPrimary.withValues(alpha: 0.94),
              fontSize: 15,
              height: 1.65,
            ),
          ),
        ),
      ],
    );
  }
}
