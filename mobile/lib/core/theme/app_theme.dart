import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';

abstract final class AppTheme {
  static ThemeData light() {
    const colors = AppColorTokens.light;
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: colors.brandPrimary,
          brightness: Brightness.light,
        ).copyWith(
          primary: colors.brandPrimary,
          onPrimary: colors.onBrandPrimary,
          secondary: colors.accent,
          onSecondary: colors.onBrandPrimary,
          surface: colors.backgroundBase,
          onSurface: colors.heading,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.backgroundBase,
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: -0.8,
        ),
        headlineLarge: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
          height: 1.15,
        ),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        labelLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ).apply(bodyColor: colors.heading, displayColor: colors.heading),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(color: colors.brandPrimary),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 20,
        ),
        hintStyle: TextStyle(
          color: colors.fieldHint,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: colors.fieldIcon,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.brandPrimary,
        selectionColor: colors.brandPrimary.withValues(alpha: 0.24),
        selectionHandleColor: colors.brandPrimary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              minimumSize: const Size.fromHeight(64),
              elevation: 0,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ).copyWith(
              overlayColor: WidgetStatePropertyAll(
                Colors.white.withValues(alpha: 0.08),
              ),
            ),
      ),
      extensions: const [colors],
    );
  }
}
