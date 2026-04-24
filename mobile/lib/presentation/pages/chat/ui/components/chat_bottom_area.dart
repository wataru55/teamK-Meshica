import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/components/app_text_field.dart';
import 'package:meshica_mobile_app/presentation/components/circular_icon_button.dart';

/// レコメンド導線と入力欄をまとめた固定下部エリアです。
class ChatBottomArea extends StatelessWidget {
  const ChatBottomArea({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onAddPressed,
    required this.onSendPressed,
    required this.onRestaurantRecommendationPressed,
    required this.onTopicRecommendationPressed,
    this.isAddEnabled = true,
    this.isSendEnabled = true,
    this.isRestaurantRecommendationEnabled = true,
    this.isTopicRecommendationEnabled = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onAddPressed;
  final VoidCallback onSendPressed;
  final VoidCallback onRestaurantRecommendationPressed;
  final VoidCallback onTopicRecommendationPressed;
  final bool isAddEnabled;
  final bool isSendEnabled;
  final bool isRestaurantRecommendationEnabled;
  final bool isTopicRecommendationEnabled;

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
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  offset: isInputActive ? const Offset(0, 1) : Offset.zero,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: isInputActive ? 0 : 1,
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: isInputActive
                          ? const SizedBox.shrink()
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _ChatRecommendationActions(
                                  onRestaurantRecommendationPressed:
                                      onRestaurantRecommendationPressed,
                                  onTopicRecommendationPressed:
                                      onTopicRecommendationPressed,
                                  isRestaurantRecommendationEnabled:
                                      isRestaurantRecommendationEnabled,
                                  isTopicRecommendationEnabled:
                                      isTopicRecommendationEnabled,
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
                _ChatComposerRow(
                  controller: controller,
                  focusNode: focusNode,
                  onAddPressed: onAddPressed,
                  onSendPressed: onSendPressed,
                  isAddEnabled: isAddEnabled,
                  isSendEnabled: isSendEnabled,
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

/// レコメンド導線ボタンを横並びで表示するアクション行です。
class _ChatRecommendationActions extends StatelessWidget {
  const _ChatRecommendationActions({
    required this.onRestaurantRecommendationPressed,
    required this.onTopicRecommendationPressed,
    this.isRestaurantRecommendationEnabled = true,
    this.isTopicRecommendationEnabled = true,
  });

  final VoidCallback onRestaurantRecommendationPressed;
  final VoidCallback onTopicRecommendationPressed;
  final bool isRestaurantRecommendationEnabled;
  final bool isTopicRecommendationEnabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ChatRecommendationButton(
            icon: Icons.autorenew_rounded,
            label: 'お店の再レコメンド',
            onPressed: onRestaurantRecommendationPressed,
            enabled: isRestaurantRecommendationEnabled,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _ChatRecommendationButton(
            icon: Icons.auto_awesome_outlined,
            label: '話題のレコメンド',
            onPressed: onTopicRecommendationPressed,
            enabled: isTopicRecommendationEnabled,
          ),
        ),
      ],
    );
  }
}

/// 個別のレコメンド導線ボタンの見た目を定義する Widget です。
class _ChatRecommendationButton extends StatelessWidget {
  const _ChatRecommendationButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final isInteractive = enabled;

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
                Icon(icon, size: 22, color: colors.brandPrimary),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                    letterSpacing: -0.3,
                    color: colors.heading.withValues(
                      alpha: isInteractive ? 1 : 0.55,
                    ),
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

/// 添付・入力・送信を並べたメッセージ入力コンポーザーです。
class _ChatComposerRow extends StatelessWidget {
  const _ChatComposerRow({
    required this.controller,
    required this.focusNode,
    required this.onAddPressed,
    required this.onSendPressed,
    this.isAddEnabled = true,
    this.isSendEnabled = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onAddPressed;
  final VoidCallback onSendPressed;
  final bool isAddEnabled;
  final bool isSendEnabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Row(
      children: [
        CircularIconButton(
          icon: Icons.add_rounded,
          size: 48,
          onPressed: onAddPressed,
          enabled: isAddEnabled,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Theme(
            data: theme.copyWith(
              textTheme: theme.textTheme.copyWith(
                bodyLarge: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.2,
                  color: colors.heading,
                ),
              ),
              inputDecorationTheme: theme.inputDecorationTheme.copyWith(
                fillColor: colors.surfaceMuted.withValues(alpha: 0.7),
                hintStyle: theme.inputDecorationTheme.hintStyle?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: colors.fieldHint,
                ),
              ),
            ),
            child: AppTextField(
              controller: controller,
              focusNode: focusNode,
              hintText: 'メッセージを入力',
              textInputAction: TextInputAction.send,
              height: 48,
            ),
          ),
        ),
        const SizedBox(width: 12),
        CircularIconButton(
          icon: Icons.send_rounded,
          size: 48,
          onPressed: onSendPressed,
          enabled: isSendEnabled,
        ),
      ],
    );
  }
}
