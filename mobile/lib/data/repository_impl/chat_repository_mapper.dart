import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/shared/mapper/unix_milliseconds_mapper.dart';
import 'package:meshica_mobile_app/data/shared/validator/api_contract_field_validator.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';

extension ChatListPartyMessagesResponseMapper on ListPartyMessagesResponse {
  List<ChatMessage> toChatMessagesOldestFirst({
    required String currentUserId,
  }) {
    return messages.reversed
        .map((message) => message.toChatMessage(currentUserId: currentUserId))
        .toList(growable: false);
  }
}

extension ChatSendPartyMessageResponseMapper on SendPartyMessageResponse {
  ChatMessage toChatMessage({required String currentUserId}) {
    validateApiContractField(
      hasMessage(),
      message: 'SendPartyMessageResponse.message must be set',
      cause: this,
    );

    return message.toChatMessage(currentUserId: currentUserId);
  }
}

extension ChatPartyMessageEventMapper on PartyMessageEvent {
  ChatMessage toChatMessage({required String currentUserId}) {
    validateApiContractField(
      hasMessage(),
      message: 'PartyMessageEvent.message must be set',
      cause: this,
    );

    return message.toChatMessage(currentUserId: currentUserId);
  }
}

extension ChatMessageMapper on Message {
  ChatMessage toChatMessage({required String currentUserId}) {
    validateApiContractField(
      hasId() && id.isNotEmpty,
      message: 'Message.id must be set',
      cause: this,
    );
    validateApiContractField(
      hasPartyId() && partyId.isNotEmpty,
      message: 'Message.partyId must be set',
      cause: this,
    );
    validateApiContractField(
      hasSenderId() && senderId.isNotEmpty,
      message: 'Message.senderId must be set',
      cause: this,
    );
    validateApiContractField(
      hasContent(),
      message: 'Message.content must be set',
      cause: this,
    );
    validateApiContractField(
      hasCreatedAtUnixMs(),
      message: 'Message.createdAtUnixMs must be set',
      cause: this,
    );
    validateApiContractField(
      hasUpdatedAtUnixMs(),
      message: 'Message.updatedAtUnixMs must be set',
      cause: this,
    );

    return ChatMessage(
      messageId: id,
      partyId: partyId,
      senderId: senderId,
      content: content,
      sentAt: utcDateTimeFromUnixMilliseconds(createdAtUnixMs.toInt()),
      lastUpdatedAt: utcDateTimeFromUnixMilliseconds(updatedAtUnixMs.toInt()),
      isMine: senderId == currentUserId,
    );
  }
}

extension ChatListPartyParticipantsResponseMapper
    on ListPartyParticipantsResponse {
  List<ChatParticipant> toChatParticipants() {
    return users
        .map((user) => user.toChatParticipant())
        .toList(growable: false);
  }
}

extension ChatParticipantUserMapper on User {
  ChatParticipant toChatParticipant() {
    validateApiContractField(
      hasId() && id.isNotEmpty,
      message: 'User.id must be set',
      cause: this,
    );
    validateApiContractField(
      hasName() && name.isNotEmpty,
      message: 'User.name must be set',
      cause: this,
    );

    return ChatParticipant(
      userId: id,
      name: name,
      avatarImageUrl: hasAvatarUrl() ? avatarUrl : null,
    );
  }
}
