part of '../home_page.dart';

/// マスコットが話しているように見せるホーム専用の軽い吹き出しです。
class _MatchingStartSpeechBubble extends StatelessWidget {
  const _MatchingStartSpeechBubble({
    required this.message,
    required this.maxWidth,
  });

  final String message;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.6,
      color: colors.onBrandPrimary,
    );

    return IgnorePointer(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.accent.withValues(alpha: 0.9),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: colors.heading.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(message, textAlign: TextAlign.start, style: textStyle),
          ),
        ),
      ),
    );
  }
}
