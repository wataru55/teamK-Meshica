part of '../matchmaking_page.dart';

/// 画面上部の検索アイコンと食事バッジをまとめたヒーロー表現です。
class _WaitingHeroIcon extends StatelessWidget {
  const _WaitingHeroIcon({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final orbSize = 96 * scale;
    final badgeSize = 40 * scale;

    return SizedBox(
      width: orbSize,
      height: orbSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.matchCtaDeep, colors.brandPrimary],
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.accent.withValues(alpha: 0.16),
                  blurRadius: 40 * scale,
                  offset: Offset(0, 24 * scale),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.search_rounded,
                size: 42 * scale,
                color: colors.onBrandPrimary,
              ),
            ),
          ),
          Positioned(
            top: -10 * scale,
            right: -10 * scale,
            child: Transform.rotate(
              angle: 12 * math.pi / 180,
              child: CircularIconButton(
                icon: Icons.restaurant_rounded,
                size: badgeSize,
                color: colors.accent,
                iconColor: colors.onBrandPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// マッチ成立演出で周囲のメンバー配置に使う軌道レイヤーです。
class _MatchedOrbit extends StatelessWidget {
  const _MatchedOrbit({required this.scale, required this.progress});

  final double scale;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
