part of '../home_page.dart';

/// ホーム画面の中心にある、波紋アニメーション付きのマッチ開始CTAです。
class _MatchingStartButton extends HookWidget {
  const _MatchingStartButton({required this.metrics, this.onTap});

  static const _rippleDuration = Duration(milliseconds: 2600);

  final _HomePageLayoutMetrics metrics;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final rippleController = useAnimationController(duration: _rippleDuration);

    useEffect(() {
      rippleController.repeat();
      return null;
    }, [rippleController]);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableSize = math.min(
          constraints.maxWidth,
          constraints.maxHeight,
        );
        final canvasPadding = metrics.matchCanvasPadding;
        final maxButtonSize = math.min(
          metrics.matchButtonMaxSize,
          math.max(
            0.0,
            (availableSize - canvasPadding) / metrics.matchOuterRingScale,
          ),
        );
        final minButtonSize = math.min(
          metrics.matchButtonMinSize,
          maxButtonSize,
        );
        final buttonSize = (availableSize * 0.8)
            .clamp(minButtonSize, maxButtonSize)
            .toDouble();
        final haloSize = buttonSize * metrics.matchHaloScale;
        final innerRingSize = buttonSize * metrics.matchInnerRingScale;
        final outerRingSize = buttonSize * metrics.matchOuterRingScale;
        final canvasSize = math.min(
          outerRingSize + canvasPadding,
          availableSize,
        );
        final iconSize = buttonSize * 0.22;

        return Center(
          child: SizedBox(
            width: canvasSize,
            height: canvasSize,
            child: AnimatedBuilder(
              animation: rippleController,
              child: _MatchingButtonFace(
                size: buttonSize,
                iconSize: iconSize,
                colors: colors,
                theme: theme,
                onTap: onTap,
              ),
              builder: (context, child) {
                final progress = rippleController.value;
                final breathe = (math.sin(progress * math.pi * 2) + 1) / 2;

                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    IgnorePointer(
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          for (final phase in [0.0, 0.3, 0.6])
                            _MatchingRippleRing(
                              progress: (progress + phase) % 1,
                              diameter: innerRingSize,
                              color: colors.matchRipple,
                            ),
                          _MatchingOutlineRing(
                            diameter: outerRingSize,
                            color: colors.matchCtaAccent.withValues(alpha: 0.4),
                          ),
                          _MatchingOutlineRing(
                            diameter: innerRingSize,
                            strokeWidth: 2,
                            color: colors.matchRipple.withValues(alpha: 0.3),
                          ),
                          _MatchingButtonGlow(
                            diameter: innerRingSize,
                            color: colors.matchRipple.withValues(
                              alpha: 0.1 + (breathe * 0.03),
                            ),
                          ),
                          SizedBox(
                            width: haloSize,
                            height: haloSize,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    colors.matchRipple.withValues(
                                      alpha: 0.18 + (breathe * 0.08),
                                    ),
                                    colors.matchRipple.withValues(
                                      alpha: 0.06 + (breathe * 0.03),
                                    ),
                                    colors.matchRipple.withValues(alpha: 0),
                                  ],
                                  stops: const [0.52, 0.8, 1],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Transform.scale(scale: 1 + (breathe * 0.012), child: child),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// 円形CTA本体の見た目とタップ領域を描画するWidgetです。
class _MatchingButtonFace extends StatelessWidget {
  const _MatchingButtonFace({
    required this.size,
    required this.iconSize,
    required this.colors,
    required this.theme,
    required this.onTap,
  });

  final double size;
  final double iconSize;
  final AppColorTokens colors;
  final ThemeData theme;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      fontSize: size * 0.094,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      height: 1.25,
      color: colors.onBrandPrimary,
      shadows: [
        Shadow(
          color: colors.heading.withValues(alpha: 0.5),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: context.t.home.matchStart.label,
      child: SizedBox(
        width: size,
        height: size,
        child: AnimatedOpacity(
          opacity: onTap == null ? 0.62 : 1,
          duration: const Duration(milliseconds: 180),
          child: Material(
            color: colors.onBrandPrimary.withValues(alpha: 0),
            shape: const CircleBorder(),
            child: Ink(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.matchCtaAccent.withValues(alpha: 0.5),
                  width: 4,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.matchCtaDeep,
                    colors.matchCtaPrimary,
                    colors.matchCtaAccent,
                  ],
                  stops: const [0, 0.52, 1],
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.onBrandPrimary.withValues(alpha: 0.4),
                    blurRadius: 22,
                    spreadRadius: -12,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                splashColor: colors.onBrandPrimary.withValues(alpha: 0.12),
                highlightColor: colors.onBrandPrimary.withValues(alpha: 0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: const Alignment(-0.24, -0.64),
                            radius: 1.05,
                            colors: [
                              colors.onBrandPrimary.withValues(alpha: 0.26),
                              colors.onBrandPrimary.withValues(alpha: 0.06),
                              colors.onBrandPrimary.withValues(alpha: 0),
                            ],
                            stops: const [0, 0.26, 0.72],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colors.onBrandPrimary.withValues(
                                alpha: 0.24,
                              ),
                              blurRadius: 20,
                              spreadRadius: -8,
                              offset: const Offset(0, -4),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: size * 0.18,
                      top: size * 0.1,
                      child: _MatchingSparkDot(
                        size: size * 0.048,
                        color: colors.onBrandPrimary.withValues(alpha: 0.92),
                      ),
                    ),
                    Positioned(
                      right: size * 0.18,
                      bottom: size * 0.16,
                      child: _MatchingSparkDot(
                        size: size * 0.064,
                        color: colors.heroHaloInner.withValues(alpha: 0.78),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(0, -size * 0.04),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.flatware_rounded,
                            size: iconSize,
                            color: colors.onBrandPrimary,
                          ),
                          SizedBox(height: size * 0.08),
                          Text(
                            context.t.home.matchStart.label,
                            textAlign: TextAlign.center,
                            style: labelStyle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchingButtonGlow extends StatelessWidget {
  const _MatchingButtonGlow({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: diameter,
      child: ClipOval(
        child: DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(color: color, blurRadius: 60, spreadRadius: -10),
            ],
          ),
        ),
      ),
    );
  }
}

/// CTAの周囲に固定表示するガイド用の円形リングです。
class _MatchingOutlineRing extends StatelessWidget {
  const _MatchingOutlineRing({
    required this.diameter,
    required this.color,
    this.strokeWidth = 1,
  });

  final double diameter;
  final double strokeWidth;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: strokeWidth),
      ),
    );
  }
}

/// 外側へ広がる波紋の1レイヤーを描画するアニメーション要素です。
class _MatchingRippleRing extends StatelessWidget {
  const _MatchingRippleRing({
    required this.progress,
    required this.diameter,
    required this.color,
  });

  final double progress;
  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = Curves.easeOutCubic.transform(progress);
    final scale = 0.96 + (t * 0.54);
    final opacity = 0.38 * (1 - t);

    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: SizedBox(
          width: diameter,
          height: diameter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0),
                  color.withValues(alpha: opacity * 0.18),
                  color.withValues(alpha: opacity * 0.08),
                  color.withValues(alpha: 0),
                ],
                stops: const [0.72, 0.84, 0.95, 1],
              ),
              border: Border.all(
                color: color.withValues(alpha: 0.9),
                width: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// CTA表面のきらめきを表現する小さな発光ドットです。
class _MatchingSparkDot extends StatelessWidget {
  const _MatchingSparkDot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6),
        ],
      ),
    );
  }
}
