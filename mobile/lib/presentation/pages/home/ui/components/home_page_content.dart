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
        Container(
          key: const ValueKey<String>('home.hero.badge'),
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
class _BuddyCard extends ConsumerWidget {
  const _BuddyCard({
    required this.metrics,
    required this.myBuddy,
    required this.isEnabled,
  });

  final _HomePageLayoutMetrics metrics;
  final MyBuddy myBuddy;
  final bool isEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final viewState = ref.watch(
      buddyViewControllerProvider(initialBuddy: myBuddy),
    );

    return Container(
      key: const ValueKey<String>('home.buddy.card'),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          if (viewState.isLinked)
            _BuddyLinkedCard(
              metrics: metrics,
              viewState: viewState,
              onUnlinkPressed: () => unawaited(
                _showDeleteBuddyConfirmDialog(context: context, ref: ref),
              ),
              onReloadPressed: () => ref
                  .read(
                    buddyViewControllerProvider(initialBuddy: myBuddy).notifier,
                  )
                  .reloadProfile(),
            )
          else
            _BuddyUnlinkedCard(
              metrics: metrics,
              isEnabled: isEnabled,
              onInviteCodePressed: () => unawaited(
                _showBuddyInviteCodeDialog(context: context, ref: ref),
              ),
              onInviteCodeInputPressed: () => unawaited(
                _showBuddyInviteCodeInputDialog(context: context, ref: ref),
              ),
            ),
        ],
      ),
    );
  }
}

class _BuddyUnlinkedCard extends StatelessWidget {
  const _BuddyUnlinkedCard({
    required this.metrics,
    required this.isEnabled,
    required this.onInviteCodePressed,
    required this.onInviteCodeInputPressed,
  });

  final _HomePageLayoutMetrics metrics;
  final bool isEnabled;
  final VoidCallback onInviteCodePressed;
  final VoidCallback onInviteCodeInputPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.t.home.buddy.title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.heading,
            fontSize: metrics.buddyTitleFontSize,
          ),
        ),
        SizedBox(height: metrics.buddyTextSpacing),
        Text(
          context.t.home.buddy.description,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: metrics.buddyBodyFontSize,
            height: 1.55,
            color: colors.heading.withValues(alpha: 0.82),
          ),
        ),
        SizedBox(height: metrics.buddyButtonSpacing),
        Opacity(
          opacity: isEnabled ? 1 : 0.56,
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: metrics.buddyButtonHeight,
                  child: ElevatedButton.icon(
                    onPressed: isEnabled ? onInviteCodePressed : null,
                    icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                    label: Text(
                      context.t.home.buddy.inviteCode.showButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
                SizedBox(height: 6 * metrics.scale),
                TextButton.icon(
                  onPressed: isEnabled ? onInviteCodeInputPressed : null,
                  icon: const Icon(Icons.keyboard_alt_outlined, size: 18),
                  label: Text(
                    context.t.home.buddy.inviteCodeInput.openButton,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: TextButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: EdgeInsets.symmetric(
                      horizontal: 8 * metrics.scale,
                      vertical: 4 * metrics.scale,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BuddyLinkedCard extends StatelessWidget {
  const _BuddyLinkedCard({
    required this.metrics,
    required this.viewState,
    required this.onUnlinkPressed,
    required this.onReloadPressed,
  });

  final _HomePageLayoutMetrics metrics;
  final BuddyViewState viewState;
  final VoidCallback onUnlinkPressed;
  final VoidCallback onReloadPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final buddy = viewState.buddy;
    final profile = viewState.profile;
    final avatarSize = _HomePageLayoutMetrics._scaleBetween(
      44,
      56,
      metrics.scale,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ProfileImageIcon(size: avatarSize, imageUrl: profile?.avatarUrl),
        SizedBox(width: 14 * metrics.scale),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BuddyLinkedLabel(metrics: metrics),
              SizedBox(height: 6 * metrics.scale),
              Text(
                profile?.name ?? context.t.home.buddy.profileUnavailable,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.heading,
                  fontSize: metrics.buddyTitleFontSize,
                ),
              ),
              if (profile != null) ...[
                SizedBox(height: 3 * metrics.scale),
                Text(
                  profile.organization.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.heading.withValues(alpha: 0.68),
                    fontSize: metrics.buddyBodyFontSize,
                  ),
                ),
              ],
              if (viewState.isProfileLoading) ...[
                SizedBox(height: 7 * metrics.scale),
                _BuddyInlineProgress(
                  message: context.t.home.buddy.profileLoading,
                ),
              ],
              if (viewState.hasProfileError && buddy != null) ...[
                SizedBox(height: 7 * metrics.scale),
                _BuddyInlineWarning(
                  icon: Icons.refresh_rounded,
                  message: context.t.home.buddy.profileLoadFailed,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onReloadPressed,
                    style: TextButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.only(top: 2),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.replay_rounded, size: 17),
                    label: Text(context.t.home.buddy.profileRetry),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(width: 8 * metrics.scale),
        TextButton(
          onPressed: onUnlinkPressed,
          style: TextButton.styleFrom(
            minimumSize: Size.zero,
            padding: EdgeInsets.symmetric(
              horizontal: 8 * metrics.scale,
              vertical: 6 * metrics.scale,
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(context.t.home.buddy.unlink),
        ),
      ],
    );
  }
}

class _BuddyLinkedLabel extends StatelessWidget {
  const _BuddyLinkedLabel({required this.metrics});

  final _HomePageLayoutMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.brandPrimary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.brandPrimary.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 10 * metrics.scale,
          vertical: 4 * metrics.scale,
        ),
        child: Text(
          context.t.home.buddy.linkedLabel,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.brandPrimary,
            fontSize: metrics.buddyBodyFontSize * 0.92,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

class _BuddyInlineProgress extends StatelessWidget {
  const _BuddyInlineProgress({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation(colors.brandPrimary),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.heading.withValues(alpha: 0.66),
              fontSize: 12,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _BuddyInlineWarning extends StatelessWidget {
  const _BuddyInlineWarning({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: colors.accent),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.heading.withValues(alpha: 0.7),
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
