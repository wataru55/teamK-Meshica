import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_composer.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_recommendation_actions.dart';

/// レコメンド導線と入力欄をまとめた固定下部エリアです。
class ChatBottomArea extends StatelessWidget {
  const ChatBottomArea({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.messageHintText,
    required this.restaurantRecommendationLabel,
    required this.topicRecommendationLabel,
    required this.onAddPressed,
    required this.onSendPressed,
    required this.onRestaurantRecommendationPressed,
    required this.onTopicRecommendationPressed,
    this.onMessageChanged,
    this.onMessageSubmitted,
    this.isAddEnabled = true,
    this.isSendEnabled = true,
    this.isSending = false,
    this.isRestaurantRecommendationEnabled = true,
    this.isTopicRecommendationEnabled = true,
    this.isRestaurantRecommendationLoading = false,
    this.isTopicRecommendationLoading = false,
    this.sendErrorText,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String messageHintText;
  final String restaurantRecommendationLabel;
  final String topicRecommendationLabel;
  final VoidCallback onAddPressed;
  final VoidCallback onSendPressed;
  final VoidCallback onRestaurantRecommendationPressed;
  final VoidCallback onTopicRecommendationPressed;
  final ValueChanged<String>? onMessageChanged;
  final ValueChanged<String>? onMessageSubmitted;
  final bool isAddEnabled;
  final bool isSendEnabled;
  final bool isSending;
  final bool isRestaurantRecommendationEnabled;
  final bool isTopicRecommendationEnabled;
  final bool isRestaurantRecommendationLoading;
  final bool isTopicRecommendationLoading;
  final String? sendErrorText;

  static const recommendationTransitionDuration = Duration(milliseconds: 220);
  static const recommendationFadeDuration = Duration(milliseconds: 180);
  static const recommendationTransitionCurve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isInputActive = focusNode.hasFocus;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.backgroundTop.withValues(alpha: 0.95),
            border: Border(
              top: BorderSide(
                color: colors.surfaceBorder.withValues(alpha: 0.35),
              ),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 17, 16, 24 + bottomPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSlide(
                  duration: recommendationTransitionDuration,
                  curve: recommendationTransitionCurve,
                  offset: isInputActive ? const Offset(0, 1) : Offset.zero,
                  child: AnimatedOpacity(
                    duration: recommendationFadeDuration,
                    opacity: isInputActive ? 0 : 1,
                    child: AnimatedSize(
                      duration: recommendationTransitionDuration,
                      curve: recommendationTransitionCurve,
                      alignment: Alignment.topCenter,
                      child: isInputActive
                          ? const SizedBox.shrink()
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ChatRecommendationActions(
                                  restaurantRecommendationLabel:
                                      restaurantRecommendationLabel,
                                  topicRecommendationLabel:
                                      topicRecommendationLabel,
                                  onRestaurantRecommendationPressed:
                                      onRestaurantRecommendationPressed,
                                  onTopicRecommendationPressed:
                                      onTopicRecommendationPressed,
                                  isRestaurantRecommendationEnabled:
                                      isRestaurantRecommendationEnabled,
                                  isTopicRecommendationEnabled:
                                      isTopicRecommendationEnabled,
                                  isRestaurantRecommendationLoading:
                                      isRestaurantRecommendationLoading,
                                  isTopicRecommendationLoading:
                                      isTopicRecommendationLoading,
                                ),
                                const Padding(
                                  padding: EdgeInsets.only(top: 16),
                                  child: _ChatBottomAreaDivider(),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),
                    ),
                  ),
                ),
                ChatMessageComposer(
                  controller: controller,
                  focusNode: focusNode,
                  onAddPressed: onAddPressed,
                  onSendPressed: onSendPressed,
                  onMessageChanged: onMessageChanged,
                  onMessageSubmitted: onMessageSubmitted,
                  messageHintText: messageHintText,
                  sendErrorText: sendErrorText,
                  isAddEnabled: isAddEnabled,
                  isSendEnabled: isSendEnabled && !isSending,
                  isInputActive: isInputActive,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 下部エリア内の区切り線を共通化した Widget です。
class _ChatBottomAreaDivider extends StatelessWidget {
  const _ChatBottomAreaDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: context.appColors.surfaceBorder.withValues(alpha: 0.4),
    );
  }
}
