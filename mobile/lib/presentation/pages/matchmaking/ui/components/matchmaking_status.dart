part of '../matchmaking_page.dart';

/// 検索中からマッチ成立への切り替わりを見せるメイン見出しです。
class _MatchStatusHeadline extends HookWidget {
  const _MatchStatusHeadline({
    required this.scale,
    required this.matchProgress,
  });

  static const _searchingDuration = Duration(milliseconds: 1400);
  static const _dotCount = 3;
  static const _dotPhaseStagger = 0.14;

  final double scale;
  final double matchProgress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final searchingController = useAnimationController(
      duration: _searchingDuration,
    );

    useEffect(() {
      searchingController.repeat();
      return null;
    }, [searchingController]);

    final searchingStyle = theme.textTheme.headlineLarge?.copyWith(
      fontSize: 48 * scale,
      height: 1,
      letterSpacing: -2.4 * scale,
      color: colors.brandPrimary,
      shadows: [
        Shadow(
          color: colors.heading.withValues(alpha: 0.05),
          offset: const Offset(0, 1),
          blurRadius: 1,
        ),
      ],
    );
    final matchedStyle = searchingStyle?.copyWith(
      fontWeight: FontWeight.w900,
      color: colors.matchCtaDeep,
    );
    final dotStyle = searchingStyle?.copyWith(letterSpacing: 0);
    final headlineSwap = _MatchmakingMotion.intervalProgress(
      matchProgress,
      0.00,
      0.26,
    );

    return AnimatedBuilder(
      animation: searchingController,
      builder: (context, child) {
        final progress = searchingController.value;

        return Semantics(
          label: headlineSwap > 0.5
              ? context.t.matchmaking.matched.semantics
              : context.t.matchmaking.searching.semantics,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 56 * scale,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: 1 - headlineSwap,
                    child: Transform.translate(
                      offset: Offset(
                        0,
                        -12 * scale * headlineSwap,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              context.t.matchmaking.searching.headline,
                              style: searchingStyle,
                            ),
                            for (var index = 0; index < _dotCount; index++)
                              Transform.translate(
                                offset: Offset(
                                  0,
                                  _dotYOffset(
                                    progress: progress,
                                    index: index,
                                    scale: scale,
                                  ),
                                ),
                                child: Text(
                                  '.',
                                  key: ValueKey(
                                    'matchmaking-searching-dot-$index',
                                  ),
                                  style: dotStyle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: headlineSwap,
                    child: Transform.translate(
                      offset: Offset(0, 14 * scale * (1 - headlineSwap)),
                      child: Text(
                        context.t.matchmaking.matched.headline,
                        style: matchedStyle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  double _dotYOffset({
    required double progress,
    required int index,
    required double scale,
  }) {
    final phase = (progress - (index * _dotPhaseStagger)) % 1;
    final upwardProgress = math.max(0.0, math.sin(phase * math.pi * 2));

    return -5 * scale * upwardProgress;
  }
}

/// 状態に応じた補足メッセージを切り替えて表示する説明文エリアです。
class _MatchStatusMessage extends StatelessWidget {
  const _MatchStatusMessage({required this.scale, required this.matchProgress});

  final double scale;
  final double matchProgress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final searchingOpacity =
        1 - _MatchmakingMotion.intervalProgress(matchProgress, 0.04, 0.30);
    final matchedOpacity = _MatchmakingMotion.intervalProgress(
      matchProgress,
      0.16,
      0.42,
    );
    final searchingStyle = theme.textTheme.bodyLarge?.copyWith(
      fontSize: 17 * scale,
      fontWeight: FontWeight.w700,
      height: 28 / 18,
      color: colors.heading.withValues(alpha: 0.96),
    );
    final matchedStyle = searchingStyle?.copyWith(
      fontSize: 17 * scale,
      height: 26 / 17,
      color: colors.heading.withValues(alpha: 0.92),
    );

    return SizedBox(
      height: 72 * scale,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Opacity(
            opacity: searchingOpacity,
            child: Transform.translate(
              offset: Offset(0, -8 * scale * matchedOpacity),
              child: Text(
                context.t.matchmaking.searching.message,
                textAlign: TextAlign.center,
                style: searchingStyle,
              ),
            ),
          ),
          Opacity(
            opacity: matchedOpacity,
            child: Transform.translate(
              offset: Offset(0, 10 * scale * (1 - matchedOpacity)),
              child: Text(
                context.t.matchmaking.matched.message,
                textAlign: TextAlign.center,
                style: matchedStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
