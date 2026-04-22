import 'package:flutter/material.dart';

@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.brandPrimary,
    required this.onBrandPrimary,
    required this.matchCtaDeep,
    required this.matchCtaPrimary,
    required this.matchCtaAccent,
    required this.matchRipple,
    required this.transparent,
    required this.backgroundBase,
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.surfaceMuted,
    required this.surfaceBorder,
    required this.errorPlateSurface,
    required this.shadowSoft,
    required this.heading,
    required this.fieldHint,
    required this.fieldIcon,
    required this.accent,
    required this.heroGlow,
    required this.heroHaloInner,
    required this.heroHaloMiddle,
    required this.statusDangerSurface,
    required this.statusDangerForeground,
  });

  static const light = AppColorTokens(
    brandPrimary: Color(0xFF2D8C3C),
    onBrandPrimary: Color(0xFFF7F3E8),
    matchCtaDeep: Color(0xFF004221),
    matchCtaPrimary: Color(0xFF008F45),
    matchCtaAccent: Color(0xFFA3E635),
    matchRipple: Color(0xFF34D399),
    transparent: Color(0x00000000),
    backgroundBase: Color(0xFFFBF6EE),
    backgroundTop: Color(0xFFFDF9F2),
    backgroundBottom: Color(0xFFF6EEDF),
    surfaceMuted: Color(0xFFF1E7D8),
    surfaceBorder: Color(0xFFE8D9C3),
    errorPlateSurface: Color(0xFFFFFFFF),
    shadowSoft: Color(0x0D000000),
    heading: Color(0xFF3F3426),
    fieldHint: Color(0x8C7A6954),
    fieldIcon: Color(0xFF8D745B),
    accent: Color(0xFFC96F4A),
    heroGlow: Color(0xFFE3A06E),
    heroHaloInner: Color(0xFFF7E8CC),
    heroHaloMiddle: Color(0xFFFCF2DF),
    statusDangerSurface: Color(0xFFFFDAD6),
    statusDangerForeground: Color(0xFFBA1A1A),
  );

  final Color brandPrimary;
  final Color onBrandPrimary;
  final Color matchCtaDeep;
  final Color matchCtaPrimary;
  final Color matchCtaAccent;
  final Color matchRipple;
  final Color transparent;
  final Color backgroundBase;
  final Color backgroundTop;
  final Color backgroundBottom;
  final Color surfaceMuted;
  final Color surfaceBorder;
  final Color errorPlateSurface;
  final Color shadowSoft;
  final Color heading;
  final Color fieldHint;
  final Color fieldIcon;
  final Color accent;
  final Color heroGlow;
  final Color heroHaloInner;
  final Color heroHaloMiddle;
  final Color statusDangerSurface;
  final Color statusDangerForeground;

  @override
  AppColorTokens copyWith({
    Color? brandPrimary,
    Color? onBrandPrimary,
    Color? matchCtaDeep,
    Color? matchCtaPrimary,
    Color? matchCtaAccent,
    Color? matchRipple,
    Color? transparent,
    Color? backgroundBase,
    Color? backgroundTop,
    Color? backgroundBottom,
    Color? surfaceMuted,
    Color? surfaceBorder,
    Color? errorPlateSurface,
    Color? shadowSoft,
    Color? heading,
    Color? fieldHint,
    Color? fieldIcon,
    Color? accent,
    Color? heroGlow,
    Color? heroHaloInner,
    Color? heroHaloMiddle,
    Color? statusDangerSurface,
    Color? statusDangerForeground,
  }) {
    return AppColorTokens(
      brandPrimary: brandPrimary ?? this.brandPrimary,
      onBrandPrimary: onBrandPrimary ?? this.onBrandPrimary,
      matchCtaDeep: matchCtaDeep ?? this.matchCtaDeep,
      matchCtaPrimary: matchCtaPrimary ?? this.matchCtaPrimary,
      matchCtaAccent: matchCtaAccent ?? this.matchCtaAccent,
      matchRipple: matchRipple ?? this.matchRipple,
      transparent: transparent ?? this.transparent,
      backgroundBase: backgroundBase ?? this.backgroundBase,
      backgroundTop: backgroundTop ?? this.backgroundTop,
      backgroundBottom: backgroundBottom ?? this.backgroundBottom,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      errorPlateSurface: errorPlateSurface ?? this.errorPlateSurface,
      shadowSoft: shadowSoft ?? this.shadowSoft,
      heading: heading ?? this.heading,
      fieldHint: fieldHint ?? this.fieldHint,
      fieldIcon: fieldIcon ?? this.fieldIcon,
      accent: accent ?? this.accent,
      heroGlow: heroGlow ?? this.heroGlow,
      heroHaloInner: heroHaloInner ?? this.heroHaloInner,
      heroHaloMiddle: heroHaloMiddle ?? this.heroHaloMiddle,
      statusDangerSurface: statusDangerSurface ?? this.statusDangerSurface,
      statusDangerForeground:
          statusDangerForeground ?? this.statusDangerForeground,
    );
  }

  @override
  AppColorTokens lerp(
    covariant ThemeExtension<AppColorTokens>? other,
    double t,
  ) {
    if (other is! AppColorTokens) {
      return this;
    }

    return AppColorTokens(
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      onBrandPrimary: Color.lerp(onBrandPrimary, other.onBrandPrimary, t)!,
      matchCtaDeep: Color.lerp(matchCtaDeep, other.matchCtaDeep, t)!,
      matchCtaPrimary: Color.lerp(matchCtaPrimary, other.matchCtaPrimary, t)!,
      matchCtaAccent: Color.lerp(matchCtaAccent, other.matchCtaAccent, t)!,
      matchRipple: Color.lerp(matchRipple, other.matchRipple, t)!,
      transparent: Color.lerp(transparent, other.transparent, t)!,
      backgroundBase: Color.lerp(backgroundBase, other.backgroundBase, t)!,
      backgroundTop: Color.lerp(backgroundTop, other.backgroundTop, t)!,
      backgroundBottom: Color.lerp(
        backgroundBottom,
        other.backgroundBottom,
        t,
      )!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      surfaceBorder: Color.lerp(surfaceBorder, other.surfaceBorder, t)!,
      errorPlateSurface: Color.lerp(
        errorPlateSurface,
        other.errorPlateSurface,
        t,
      )!,
      shadowSoft: Color.lerp(shadowSoft, other.shadowSoft, t)!,
      heading: Color.lerp(heading, other.heading, t)!,
      fieldHint: Color.lerp(fieldHint, other.fieldHint, t)!,
      fieldIcon: Color.lerp(fieldIcon, other.fieldIcon, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      heroGlow: Color.lerp(heroGlow, other.heroGlow, t)!,
      heroHaloInner: Color.lerp(heroHaloInner, other.heroHaloInner, t)!,
      heroHaloMiddle: Color.lerp(heroHaloMiddle, other.heroHaloMiddle, t)!,
      statusDangerSurface: Color.lerp(
        statusDangerSurface,
        other.statusDangerSurface,
        t,
      )!,
      statusDangerForeground: Color.lerp(
        statusDangerForeground,
        other.statusDangerForeground,
        t,
      )!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColorTokens get appColors {
    final extension = Theme.of(this).extension<AppColorTokens>();
    assert(
      extension != null,
      'AppColorTokens is not available in the current theme.',
    );
    return extension!;
  }
}
