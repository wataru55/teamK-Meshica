import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';

/// チャット下部に表示するレコメンド導線のアクション群です。
class ChatRecommendationActions extends StatelessWidget {
  const ChatRecommendationActions({
    super.key,
    required this.restaurantRecommendationLabel,
    required this.topicRecommendationLabel,
    required this.onRestaurantRecommendationPressed,
    required this.onTopicRecommendationPressed,
    this.isRestaurantRecommendationEnabled = true,
    this.isTopicRecommendationEnabled = true,
    this.isRestaurantRecommendationLoading = false,
    this.isTopicRecommendationLoading = false,
  });

  final String restaurantRecommendationLabel;
  final String topicRecommendationLabel;
  final VoidCallback onRestaurantRecommendationPressed;
  final VoidCallback onTopicRecommendationPressed;
  final bool isRestaurantRecommendationEnabled;
  final bool isTopicRecommendationEnabled;
  final bool isRestaurantRecommendationLoading;
  final bool isTopicRecommendationLoading;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ChatRecommendationButton(
            icon: Icons.autorenew_rounded,
            label: restaurantRecommendationLabel,
            onPressed: onRestaurantRecommendationPressed,
            enabled: isRestaurantRecommendationEnabled,
            isLoading: isRestaurantRecommendationLoading,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _ChatRecommendationButton(
            icon: Icons.auto_awesome_outlined,
            label: topicRecommendationLabel,
            onPressed: onTopicRecommendationPressed,
            enabled: isTopicRecommendationEnabled,
            isLoading: isTopicRecommendationLoading,
          ),
        ),
      ],
    );
  }
}

class _ChatRecommendationButton extends StatelessWidget {
  const _ChatRecommendationButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.isLoading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final isInteractive = enabled && !isLoading;

    return Semantics(
      button: true,
      enabled: isInteractive,
      label: label,
      child: Material(
        color: colors.surfaceMuted.withValues(alpha: 0.66),
        borderRadius: BorderRadius.circular(32),
        child: InkWell(
          onTap: isInteractive ? onPressed : null,
          borderRadius: BorderRadius.circular(32),
          child: Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: colors.surfaceBorder.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: isLoading
                      ? _ChatRecommendationLoadingIndicator(
                          key: const ValueKey(
                            'chat_recommendation_button_loading',
                          ),
                          color: colors.brandPrimary,
                        )
                      : Icon(
                          icon,
                          key: const ValueKey(
                            'chat_recommendation_button_icon',
                          ),
                          size: 22,
                          color: colors.brandPrimary,
                        ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                    letterSpacing: 0,
                    color: colors.heading.withValues(alpha: 1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatRecommendationLoadingIndicator extends StatelessWidget {
  const _ChatRecommendationLoadingIndicator({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 22,
      child: CircularProgressIndicator(
        strokeWidth: 2.6,
        strokeCap: StrokeCap.round,
        valueColor: AlwaysStoppedAnimation(color),
        backgroundColor: color.withValues(alpha: 0.18),
      ),
    );
  }
}
