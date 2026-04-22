import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/circular_icon_button.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

part 'components/matchmaking_actions.dart';
part 'components/matchmaking_avatar.dart';
part 'components/matchmaking_hero.dart';
part 'components/matchmaking_slots.dart';
part 'components/matchmaking_status.dart';
part 'components/matchmaking_waiting_canvas.dart';

/// Figma の待機画面を再現した、マッチメイキング中のメインページです。
class MatchmakingPage extends StatelessWidget {
  const MatchmakingPage({
    super.key,
    this.searchingDuration = const Duration(seconds: 5),
    this.matchedMemberCount = _WaitingCanvas.maxMatchedMemberCount,
    this.debugMatchProgress,
  }) : assert(
         matchedMemberCount >= 0 &&
             matchedMemberCount <= _WaitingCanvas.maxMatchedMemberCount,
         'matchedMemberCount must be between 0 and '
         '${_WaitingCanvas.maxMatchedMemberCount}.',
       ),
       assert(
         debugMatchProgress == null ||
             (debugMatchProgress >= 0 && debugMatchProgress <= 1),
         'debugMatchProgress must be between 0.0 and 1.0.',
       );

  final Duration searchingDuration;
  final int matchedMemberCount;
  final double? debugMatchProgress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.backgroundBase,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: const Alignment(-0.9, -1),
            end: const Alignment(0.85, 1),
            colors: [
              colors.backgroundTop,
              colors.backgroundBase,
              colors.backgroundBottom,
            ],
            stops: const [0, 0.48, 1],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -88,
              left: -40,
              child: AmbientGlow(
                size: 220,
                color: colors.brandPrimary.withValues(alpha: 0.14),
              ),
            ),
            Positioned(
              right: -48,
              bottom: -72,
              child: AmbientGlow(
                size: 236,
                color: colors.heroGlow.withValues(alpha: 0.12),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: _WaitingCanvas.referenceWidth,
                          maxHeight: constraints.maxHeight - 72,
                        ),
                        child: _WaitingCanvas(
                          searchingDuration: searchingDuration,
                          matchedMemberCount: matchedMemberCount,
                          debugMatchProgress: debugMatchProgress,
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
