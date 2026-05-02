import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/extension/chat_message_ui_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_bubble.dart';

/// メッセージ一覧を描画するチャット本文エリアです。
class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.messages,
    required this.participantsByUserId,
    required this.scrollController,
    this.onParticipantPressed,
    this.onUrlPressed,
  });

  final List<ChatMessage> messages;
  final Map<String, ChatParticipant> participantsByUserId;
  final ScrollController scrollController;
  final ValueChanged<String>? onParticipantPressed;
  final ValueChanged<Uri>? onUrlPressed;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: scrollController,
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final messageIndex = messages.length - 1 - index;
        final message = messages[messageIndex];
        final participant = participantsByUserId[message.senderId];

        if (message.isMine) {
          return ChatOutgoingMessage(
            key: ValueKey(message.messageId),
            message: message.content,
            sentTimeLabel: message.sentTimeLabel,
            onUrlPressed: onUrlPressed,
          );
        }

        return ChatIncomingMessage(
          key: ValueKey(message.messageId),
          message: message.content,
          sentTimeLabel: message.sentTimeLabel,
          senderName: participant?.name,
          senderImageUrl: participant?.avatarImageUrl,
          onUrlPressed: onUrlPressed,
          onSenderPressed: onParticipantPressed == null
              ? null
              : () => onParticipantPressed!(message.senderId),
        );
      },
      separatorBuilder: (_, _) => const SizedBox(height: 18),
    );
  }
}
