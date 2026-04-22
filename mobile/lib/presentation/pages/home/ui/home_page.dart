import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

part 'components/home_page_layout_metrics.dart';
part 'components/home_page_content.dart';
part 'components/home_page_matching_start_button.dart';

/// ホーム画面全体のレイアウトと主要セクションの並びを構成するページです。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _horizontalPadding = 24.0;
  static const _maxContentWidth = 448.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      body: MeshicaGradientBackground(
        child: Stack(
          children: [
            Positioned(
              top: 132,
              left: -76,
              child: AmbientGlow(
                size: 208,
                color: colors.heroGlow.withValues(alpha: 0.14),
              ),
            ),
            Positioned(
              top: 332,
              right: -92,
              child: AmbientGlow(
                size: 240,
                color: colors.heroGlow.withValues(alpha: 0.14),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final metrics = _HomePageLayoutMetrics.fromConstraints(
                    constraints,
                    horizontalPadding: _horizontalPadding,
                    maxContentWidth: _maxContentWidth,
                  );

                  return Padding(
                    padding: EdgeInsets.fromLTRB(
                      _horizontalPadding,
                      metrics.topPadding,
                      _horizontalPadding,
                      metrics.bottomPadding,
                    ),
                    child: Center(
                      child: SizedBox(
                        width: metrics.contentWidth,
                        height: metrics.contentHeight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _HeroCopy(metrics: metrics),
                            SizedBox(height: metrics.heroToCtaSpacing),
                            Expanded(
                              child: _MatchingStartButton(metrics: metrics),
                            ),
                            SizedBox(height: metrics.ctaToCardSpacing),
                            _BuddyCard(metrics: metrics),
                          ],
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
