part of '../home_page.dart';

/// CTA背面の波紋、固定リング、ハローをまとめた演出レイヤーです。
class _MatchingStartCtaEffects extends StatelessWidget {
  const _MatchingStartCtaEffects({
    required this.progress,
    required this.breathe,
    required this.haloSize,
    required this.innerRingSize,
    required this.outerRingSize,
    required this.colors,
  });

  final double progress;
  final double breathe;
  final double haloSize;
  final double innerRingSize;
  final double outerRingSize;
  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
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
