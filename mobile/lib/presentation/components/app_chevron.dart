import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';

enum AppChevronDirection { right, left, up, down }

/// 共通で使うシェブロンアイコンです。
///
/// ベースの右向きシェブロンを回転させて、全方向で同じ見た目を保ちます。
class AppChevron extends StatelessWidget {
  const AppChevron({
    this.direction = AppChevronDirection.right,
    this.color,
    this.size = 22,
    super.key,
  }) : assert(size > 0, 'size must be greater than 0');

  final AppChevronDirection direction;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ExcludeSemantics(
      child: RotatedBox(
        quarterTurns: _quarterTurns(direction),
        child: Icon(
          Icons.chevron_right_rounded,
          color: color ?? colors.brandPrimary,
          size: size,
        ),
      ),
    );
  }

  static int _quarterTurns(AppChevronDirection direction) {
    return switch (direction) {
      AppChevronDirection.right => 0,
      AppChevronDirection.down => 1,
      AppChevronDirection.left => 2,
      AppChevronDirection.up => 3,
    };
  }
}

class _AppChevronPreviewFrame extends StatelessWidget {
  const _AppChevronPreviewFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    );
  }
}

@Preview(name: 'App Chevron Right')
Widget appChevronRightPreview() {
  return const _AppChevronPreviewFrame(child: AppChevron());
}

@Preview(name: 'App Chevron Left')
Widget appChevronLeftPreview() {
  return const _AppChevronPreviewFrame(
    child: AppChevron(direction: AppChevronDirection.left),
  );
}

@Preview(name: 'App Chevron Up')
Widget appChevronUpPreview() {
  return const _AppChevronPreviewFrame(
    child: AppChevron(direction: AppChevronDirection.up),
  );
}

@Preview(name: 'App Chevron Down')
Widget appChevronDownPreview() {
  return const _AppChevronPreviewFrame(
    child: AppChevron(direction: AppChevronDirection.down),
  );
}
