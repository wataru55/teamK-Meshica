part of '../home_page.dart';

/// 画面上部のコピーと待機人数バッジを表示する紹介セクションです。
class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.metrics,
    required this.badgeText,
    required this.badgeStatusText,
  });

  final _HomePageLayoutMetrics metrics;
  final String badgeText;
  final String badgeStatusText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Column(
      children: [
        Text(
          context.t.home.heroTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: metrics.titleFontSize,
            height: 1.2,
            letterSpacing: -0.9,
            color: colors.heading.withValues(alpha: 0.96),
          ),
        ),
        SizedBox(height: 18 * metrics.scale),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: metrics.badgeHorizontalPadding,
            vertical: metrics.badgeVerticalPadding,
          ),
          decoration: BoxDecoration(
            color: colors.brandPrimary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: colors.brandPrimary.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: metrics.badgeDotSize,
                height: metrics.badgeDotSize,
                decoration: BoxDecoration(
                  color: colors.brandPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: metrics.badgeSpacing),
              Text(
                badgeText,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: metrics.badgeFontSize,
                  letterSpacing: 0.4,
                  color: colors.brandPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10 * metrics.scale),
        Text(
          badgeStatusText,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: metrics.badgeFontSize * 0.9,
            height: 1.4,
            color: colors.heading.withValues(alpha: 0.66),
          ),
        ),
      ],
    );
  }
}

/// バディ機能の概要と導線をまとめた補助カードです。
class _BuddyCard extends StatelessWidget {
  const _BuddyCard({
    required this.metrics,
    required this.isEnabled,
    required this.onPressed,
  });

  final _HomePageLayoutMetrics metrics;
  final bool isEnabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        metrics.buddyCardHorizontalPadding,
        metrics.buddyCardTopPadding,
        metrics.buddyCardHorizontalPadding,
        metrics.buddyCardBottomPadding,
      ),
      decoration: BoxDecoration(
        color: colors.backgroundTop.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.brandPrimary.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: colors.heading.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            context.t.home.buddy.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.heading,
              fontSize: metrics.buddyTitleFontSize,
            ),
          ),
          SizedBox(height: metrics.buddyTextSpacing),
          Text(
            context.t.home.buddy.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: metrics.buddyBodyFontSize,
              height: 1.55,
              color: colors.heading.withValues(alpha: 0.82),
            ),
          ),
          SizedBox(height: metrics.buddyButtonSpacing),
          AbsorbPointer(
            absorbing: !isEnabled,
            child: Opacity(
              opacity: isEnabled ? 1 : 0.56,
              child: PrimaryButton.icon(
                label: context.t.home.buddy.cta,
                icon: Icons.people_alt_outlined,
                height: metrics.buddyButtonHeight,
                onPressed: onPressed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
