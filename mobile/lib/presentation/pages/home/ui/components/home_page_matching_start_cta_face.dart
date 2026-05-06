part of '../home_page.dart';

/// マスコットの手前に重なる円形CTA本体とタップ領域です。
class _MatchingStartCtaFace extends StatelessWidget {
  const _MatchingStartCtaFace({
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
      fontWeight: FontWeight.w800,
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
        key: const ValueKey<String>('home.matchStart.buttonFace'),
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
