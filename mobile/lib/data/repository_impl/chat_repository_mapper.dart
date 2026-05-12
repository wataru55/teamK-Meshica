import 'package:meshica_mobile_app/core/normalization/string_ex.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/shared/mapper/unix_milliseconds_mapper.dart';
import 'package:meshica_mobile_app/data/shared/validator/api_contract_field_validator.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';

extension ChatListPartyMessagesResponseMapper on ListPartyMessagesResponse {
  List<ChatMessage> toChatMessagesOldestFirst({required String currentUserId}) {
    return messages.reversed
        .map((message) => message.toChatMessage(currentUserId: currentUserId))
        .toList(growable: false);
  }
}

extension ChatSendPartyMessageResponseMapper on SendPartyMessageResponse {
  ChatMessage toChatMessage({required String currentUserId}) {
    validateApiContractFieldPresence(
      hasMessage(),
      fieldPath: 'SendPartyMessageResponse.message',
      cause: this,
    );

    return message.toChatMessage(currentUserId: currentUserId);
  }
}

extension ChatPartyMessageEventMapper on PartyMessageEvent {
  ChatMessage toChatMessage({required String currentUserId}) {
    validateApiContractFieldPresence(
      hasMessage(),
      fieldPath: 'PartyMessageEvent.message',
      cause: this,
    );

    return message.toChatMessage(currentUserId: currentUserId);
  }
}

extension ChatMessageMapper on Message {
  ChatMessage toChatMessage({required String currentUserId}) {
    validateApiContractNonEmptyString(id, fieldPath: 'Message.id', cause: this);
    validateApiContractNonEmptyString(
      partyId,
      fieldPath: 'Message.partyId',
      cause: this,
    );
    validateApiContractNonEmptyString(
      senderId,
      fieldPath: 'Message.senderId',
      cause: this,
    );
    validateApiContractNonEmptyString(
      content,
      fieldPath: 'Message.content',
      cause: this,
    );
    validateApiContractPositiveInt(
      createdAtUnixMs.toInt(),
      fieldPath: 'Message.createdAtUnixMs',
      cause: this,
    );
    validateApiContractPositiveInt(
      updatedAtUnixMs.toInt(),
      fieldPath: 'Message.updatedAtUnixMs',
      cause: this,
    );

    return ChatMessage(
      messageId: id,
      partyId: partyId,
      senderId: senderId,
      isBot: isBot,
      content: content,
      ogpImageUrl: ogpImageUrl.trimmedNonEmptyOrNull,
      ogpImageDescription: ogpImageDescription.trimmedNonEmptyOrNull,
      sentAt: utcDateTimeFromUnixMilliseconds(createdAtUnixMs.toInt()),
      lastUpdatedAt: utcDateTimeFromUnixMilliseconds(updatedAtUnixMs.toInt()),
      isMine: !isBot && senderId == currentUserId,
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
    validateApiContractNonEmptyString(id, fieldPath: 'User.id', cause: this);
    validateApiContractNonEmptyString(
      name,
      fieldPath: 'User.name',
      cause: this,
    );

    return ChatParticipant(
      userId: id,
      name: name,
      avatarImageUrl: avatarUrl.isEmpty ? null : avatarUrl,
    );
  }
}
