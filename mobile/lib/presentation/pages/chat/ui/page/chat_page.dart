import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/components/app_divider.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_bottom_area.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_list.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_participant_strip.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

/// グループチャット画面全体のレイアウトを構成するページです。
class ChatPage extends HookWidget {
  const ChatPage({super.key, this.groupId, this.participantUserIds});

  final String? groupId;
  final List<String>? participantUserIds;

  static const _profileImageUrl =
      'https://assets.st-note.com/img/1760602521-BZbs2PqEFLzmhkyRno3UVXHg.jpg';
  static const _fallbackParticipantUserIds = [
    'chat-member-1',
    'chat-member-2',
    'chat-member-3',
    'chat-member-4',
    'chat-member-5',
  ];

  static void _handleAddPressed() {}

  static void _handleSendPressed() {}

  static void _handleIncomingSenderPressed() {}

  static void _handleRestaurantRecommendationPressed() {}

  static void _handleTopicRecommendationPressed() {}

  @override
  Widget build(BuildContext context) {
    final messageController = useTextEditingController();
    final messageFocusNode = useFocusNode();
    useListenable(messageController);
    useListenable(messageFocusNode);
    final colors = context.appColors;
    final roomTitle = groupId == null ? 'グループチャット' : '$groupId';
    final resolvedParticipantUserIds =
        participantUserIds ?? _fallbackParticipantUserIds;
    final isSendEnabled = messageController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.backgroundTop,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back_rounded, color: colors.brandPrimary),
        ),
        title: Text(
          roomTitle,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.heading,
          ),
        ),
      ),
      body: MeshicaGradientBackground(
        topColor: colors.backgroundTop,
        middleColor: colors.backgroundBase,
        bottomColor: colors.backgroundBase,
        child: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  ChatParticipantStrip(
                    imageUrl: _profileImageUrl,
                    participantUserIds: resolvedParticipantUserIds,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28),
                    child: AppDivider(),
                  ),
                  const Expanded(
                    child: ChatMessageList(
                      incomingSenderImageUrl: _profileImageUrl,
                      onIncomingSenderPressed: _handleIncomingSenderPressed,
                    ),
                  ),
                  ChatBottomArea(
                    controller: messageController,
                    focusNode: messageFocusNode,
                    onAddPressed: _handleAddPressed,
                    onSendPressed: _handleSendPressed,
                    onRestaurantRecommendationPressed:
                        _handleRestaurantRecommendationPressed,
                    onTopicRecommendationPressed:
                        _handleTopicRecommendationPressed,
                    isSendEnabled: isSendEnabled,
                    isRestaurantRecommendationEnabled: false,
                    isTopicRecommendationEnabled: false,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
