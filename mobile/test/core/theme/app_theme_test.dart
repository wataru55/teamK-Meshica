import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';

void main() {
  group('正常系', () {
    test('テキスト選択色をブランドカラーへ揃える', () {
      final theme = AppTheme.light();
      final selectionTheme = theme.textSelectionTheme;

      expect(selectionTheme.cursorColor, AppColorTokens.light.brandPrimary);
      expect(
        selectionTheme.selectionColor,
        AppColorTokens.light.brandPrimary.withValues(alpha: 0.24),
      );
      expect(
        selectionTheme.selectionHandleColor,
        AppColorTokens.light.brandPrimary,
      );
    });
  });
}
