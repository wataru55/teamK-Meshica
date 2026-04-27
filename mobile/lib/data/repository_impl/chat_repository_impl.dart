import 'package:meshica_mobile_app/data/repository_impl/chat_repository_mapper.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/chat_api_service.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';

/// `InteractionService` のチャット API を domain 契約へ変換する Repository 実装です。
final class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._apiService);

  final ChatApiService _apiService;

  @override
  Future<List<ChatMessage>> listPartyMessages({
    required String partyId,
    required String currentUserId,
    int limit = 50,
    String? beforeMessageId,
  }) async {
    try {
      final response = await _apiService.listPartyMessages(
        ListPartyMessagesRequest(
          partyId: partyId,
          limit: limit,
          beforeMessageId: beforeMessageId,
        ),
      );

      return response.toChatMessagesOldestFirst(
        currentUserId: currentUserId,
      );
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }

  @override
  Future<List<ChatParticipant>> listPartyParticipants({
    required String partyId,
  }) async {
    try {
      final response = await _apiService.listPartyParticipants(
        ListPartyParticipantsRequest(partyId: partyId),
      );

      return response.toChatParticipants();
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }

  @override
  Future<ChatMessage> sendPartyMessage({
    required String partyId,
    required String content,
    required String currentUserId,
  }) async {
    try {
      final response = await _apiService.sendPartyMessage(
        SendPartyMessageRequest(partyId: partyId, content: content),
      );

      return response.toChatMessage(currentUserId: currentUserId);
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({
    required String currentUserId,
  }) async* {
    late final Stream<PartyMessageEvent> responseStream;

    try {
      responseStream = _apiService.subscribeMyMessageEvents(
        SubscribeMyMessageEventsRequest(),
      );
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }

    try {
      await for (final event in responseStream) {
        yield event.toChatMessage(currentUserId: currentUserId);
      }
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }
}
