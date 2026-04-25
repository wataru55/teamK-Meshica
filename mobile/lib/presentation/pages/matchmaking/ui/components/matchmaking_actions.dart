part of '../matchmaking_page.dart';

/// マッチング画面下部のアクションエリアを構成するコンポーネント群です。
class _MatchActionArea extends StatelessWidget {
  const _MatchActionArea({
    required this.scale,
    required this.phase,
    required this.matchProgress,
    required this.isCancelling,
    required this.onCancel,
    required this.onOpenChat,
  });

  final double scale;
  final MatchmakingPhase phase;
  final double matchProgress;
  final bool isCancelling;
  final VoidCallback onCancel;
  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    final cancelOpacity = phase == MatchmakingPhase.searching ? 1.0 : 0.0;
    final buttonOpacity = phase == MatchmakingPhase.matched
        ? _MatchmakingMotion.intervalProgress(matchProgress, 0.56, 0.92)
        : 0.0;

    return SizedBox(
      height: 72 * scale,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (phase == MatchmakingPhase.searching)
            IgnorePointer(
              ignoring: cancelOpacity < 0.2 || isCancelling,
              child: Opacity(
                opacity: cancelOpacity,
                child: Transform.translate(
                  offset: Offset(0, 8 * scale * (1 - cancelOpacity)),
                  child: _CancelMatchmakingButton(
                    onPressed: onCancel,
                    isEnabled: !isCancelling,
                  ),
                ),
              ),
            ),
          if (phase == MatchmakingPhase.matched)
            IgnorePointer(
              ignoring: buttonOpacity == 0,
              child: Opacity(
                opacity: buttonOpacity,
                child: Transform.translate(
                  offset: Offset(0, 14 * scale * (1 - buttonOpacity)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8 * scale),
                    child: PrimaryButton.icon(
                      label: context.t.matchmaking.openChat,
                      icon: Icons.chat_bubble_rounded,
                      onPressed: onOpenChat,
                      height: 64 * scale,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 待機状態を離脱するための下部キャンセル導線です。
class _CancelMatchmakingButton extends StatelessWidget {
  const _CancelMatchmakingButton({
    required this.onPressed,
    required this.isEnabled,
  });

  final VoidCallback onPressed;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label: context.t.common.cancel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: isEnabled ? onPressed : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: colors.surfaceBorder, width: 1),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                context.t.common.cancel,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 20 / 14,
                  color: colors.heading.withValues(
                    alpha: isEnabled ? 1 : 0.56,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
