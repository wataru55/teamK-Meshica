import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';

/// 共通で使う区切り線コンポーネントです。
class AppDivider extends StatelessWidget {
  const AppDivider({
    this.height = 1,
    this.thickness = 1,
    this.color,
    super.key,
  }) : assert(height >= 0, 'height must be greater than or equal to 0'),
       assert(
         thickness >= 0,
         'thickness must be greater than or equal to 0',
       );

  final double height;
  final double thickness;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Divider(
      height: height,
      thickness: thickness,
      color: color ?? colors.surfaceBorder.withValues(alpha: 0.7),
    );
  }
}

class _AppDividerPreviewFrame extends StatelessWidget {
  const _AppDividerPreviewFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 280,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'App Divider')
Widget appDividerPreview() {
  return const _AppDividerPreviewFrame(child: AppDivider());
}
