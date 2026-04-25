part of '../matchmaking_page.dart';

/// 中央に表示する、自分自身のプロフィール画像スロットです。
class _CurrentUserAvatar extends HookWidget {
  const _CurrentUserAvatar({
    required this.scale,
    required this.matchProgress,
    required this.hasResolvedUser,
    required this.imageUrl,
  });

  static const _rippleDuration = Duration(milliseconds: 2800);

  final double scale;
  final double matchProgress;
  final bool hasResolvedUser;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final size = _WaitingCanvas._currentUserAvatarSize * scale;
    final canvasSize = size * 3.0;
    final rippleController = useAnimationController(duration: _rippleDuration);

    useEffect(() {
      rippleController.repeat();
      return null;
    }, [rippleController]);

    final rippleOpacity =
        1 - _MatchmakingMotion.intervalProgress(matchProgress, 0.00, 0.28);

    return AnimatedBuilder(
      animation: rippleController,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colors.brandPrimary, width: 4 * scale),
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.5),
              spreadRadius: 8 * scale,
            ),
            BoxShadow(
              color: colors.heading.withValues(alpha: 0.10),
              blurRadius: 25 * scale,
              offset: Offset(0, 20 * scale),
            ),
            BoxShadow(
              color: colors.heading.withValues(alpha: 0.08),
              blurRadius: 10 * scale,
              offset: Offset(0, 8 * scale),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(4 * scale),
          child: hasResolvedUser
              ? _ResolvedMatchProfileAvatar(
                  size: size - (8 * scale),
                  imageUrl: imageUrl,
                )
              : _EmptyProfileSlot(size: size - (8 * scale)),
        ),
      ),
      builder: (context, child) {
        final progress = rippleController.value;
        final breathe = (math.sin(progress * math.pi * 2) + 1) / 2;

        return SizedBox.square(
          dimension: size,
          child: OverflowBox(
            minWidth: size,
            minHeight: size,
            maxWidth: canvasSize,
            maxHeight: canvasSize,
            alignment: Alignment.center,
            child: SizedBox.square(
              dimension: canvasSize,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  IgnorePointer(
                    child: Opacity(
                      opacity: rippleOpacity,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: size * 1.18,
                            height: size * 1.18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  colors.matchRipple.withValues(
                                    alpha: 0.14 + (breathe * 0.05),
                                  ),
                                  colors.matchRipple.withValues(alpha: 0.02),
                                  Colors.transparent,
                                ],
                                stops: const [0, 0.55, 1],
                              ),
                            ),
                          ),
                          for (final phase in [0.0, 0.28, 0.56])
                            _CurrentUserRippleRing(
                              progress: (progress + phase) % 1,
                              size: size,
                              scale: scale,
                              color: colors.matchRipple,
                            ),
                          Container(
                            width: size * 1.26,
                            height: size * 1.26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: colors.matchRipple.withValues(
                                    alpha: 0.12 + (breathe * 0.06),
                                  ),
                                  blurRadius: (24 + (breathe * 14)) * scale,
                                  spreadRadius: (4 + (breathe * 3)) * scale,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: 1 + (breathe * 0.012 * (1 - (matchProgress * 0.6))),
                    child: child,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 自分のアバターの周囲に広がる波紋リングを描画するパーツです。
class _CurrentUserRippleRing extends StatelessWidget {
  const _CurrentUserRippleRing({
    required this.progress,
    required this.size,
    required this.scale,
    required this.color,
  });

  final double progress;
  final double size;
  final double scale;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final easedProgress = Curves.easeOutCubic.transform(progress);
    final diameter = size + (size * 2.0 * easedProgress);
    final opacity = (1 - Curves.easeIn.transform(progress)) * 0.38;
    final strokeWidth = ((2.8 - (easedProgress * 1.6)).clamp(1.0, 2.8)) * scale;

    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: opacity),
          width: strokeWidth,
        ),
      ),
    );
  }
}
