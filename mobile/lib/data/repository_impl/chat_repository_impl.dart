import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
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
  }) {
    connect.CancelableSignal? cancelSignal;
    StreamSubscription<PartyMessageEvent>? responseSubscription;
    late final StreamController<ChatMessage> controller;

    controller = StreamController<ChatMessage>(
      onListen: () {
        cancelSignal = connect.CancelableSignal();

        try {
          final responseStream = _apiService.subscribeMyMessageEvents(
            SubscribeMyMessageEventsRequest(),
            signal: cancelSignal,
          );

          responseSubscription = responseStream.listen(
            (event) {
              try {
                controller.add(
                  event.toChatMessage(currentUserId: currentUserId),
                );
              } on Exception catch (e, st) {
                controller.addError(mapRepositoryException(e, st), st);
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              if (error is Exception) {
                controller.addError(
                  mapRepositoryException(error, stackTrace),
                  stackTrace,
                );
              } else {
                controller.addError(error, stackTrace);
              }
              unawaited(controller.close());
            },
            onDone: controller.close,
          );
        } on Exception catch (e, st) {
          cancelSignal?.cancel(e);
          controller.addError(mapRepositoryException(e, st), st);
          unawaited(controller.close());
        }
      },
      onPause: () => responseSubscription?.pause(),
      onResume: () => responseSubscription?.resume(),
      onCancel: () async {
        cancelSignal?.cancel();
        await responseSubscription?.cancel();
      },
    );

    return controller.stream;
  }
}
