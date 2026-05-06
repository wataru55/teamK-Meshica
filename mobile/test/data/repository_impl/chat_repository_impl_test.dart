import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/chat_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/chat_api_service.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';

void main() {
  group('正常系', () {
    test('listPartyMessagesでレスポンスを時系列順のChatMessageへ変換できる', () async {
      final apiService = FakeChatApiService(
        listPartyMessagesHandler: (request) async {
          expect(request.partyId, 'party-1');
          expect(request.limit, 50);
          expect(request.hasBeforeMessageId(), isFalse);

          return _listPartyMessagesResponseFromProto3Json({
            'messages': [
              {
                'id': 'message-3',
                'partyId': 'party-1',
                'senderId': 'user-2',
                'content': '後でお店を見ます',
                'createdAtUnixMs': '3000',
                'updatedAtUnixMs': '3000',
              },
              {
                'id': 'message-2',
                'partyId': 'party-1',
                'senderId': 'user-1',
                'content': '12:30 でどうですか',
                'createdAtUnixMs': '2000',
                'updatedAtUnixMs': '2500',
              },
              {
                'id': 'message-1',
                'partyId': 'party-1',
                'senderId': 'user-2',
                'content': 'よろしくお願いします',
                'createdAtUnixMs': '1000',
                'updatedAtUnixMs': '1000',
              },
            ],
          });
        },
      );
      final repository = ChatRepositoryImpl(apiService);

      final messages = await repository.listPartyMessages(
        partyId: 'party-1',
        currentUserId: 'user-1',
      );

      expect(
        messages,
        <ChatMessage>[
          ChatMessage(
            messageId: 'message-1',
            partyId: 'party-1',
            senderId: 'user-2',
            content: 'よろしくお願いします',
            sentAt: DateTime.fromMillisecondsSinceEpoch(1000, isUtc: true),
            lastUpdatedAt: DateTime.fromMillisecondsSinceEpoch(
              1000,
              isUtc: true,
            ),
            isMine: false,
          ),
          ChatMessage(
            messageId: 'message-2',
            partyId: 'party-1',
            senderId: 'user-1',
            content: '12:30 でどうですか',
            sentAt: DateTime.fromMillisecondsSinceEpoch(2000, isUtc: true),
            lastUpdatedAt: DateTime.fromMillisecondsSinceEpoch(
              2500,
              isUtc: true,
            ),
            isMine: true,
          ),
          ChatMessage(
            messageId: 'message-3',
            partyId: 'party-1',
            senderId: 'user-2',
            content: '後でお店を見ます',
            sentAt: DateTime.fromMillisecondsSinceEpoch(3000, isUtc: true),
            lastUpdatedAt: DateTime.fromMillisecondsSinceEpoch(
              3000,
              isUtc: true,
            ),
            isMine: false,
          ),
        ],
      );
    });

    test('listPartyMessagesで追加取得用のbeforeMessageIdを送信できる', () async {
      final apiService = FakeChatApiService(
        listPartyMessagesHandler: (request) async {
          return ListPartyMessagesResponse();
        },
      );
      final repository = ChatRepositoryImpl(apiService);

      await repository.listPartyMessages(
        partyId: 'party-1',
        currentUserId: 'user-1',
        limit: 20,
        beforeMessageId: 'message-10',
      );

      final request = apiService.lastListPartyMessagesRequest;
      expect(request, isNotNull);
      expect(request!.partyId, 'party-1');
      expect(request.limit, 20);
      expect(request.hasBeforeMessageId(), isTrue);
      expect(request.beforeMessageId, 'message-10');
    });

    test('listPartyMessagesでbotとOGP情報をChatMessageへ変換できる', () async {
      final apiService = FakeChatApiService(
        listPartyMessagesHandler: (_) async {
          return _listPartyMessagesResponseFromProto3Json({
            'messages': [
              {
                'id': 'message-bot',
                'partyId': 'party-1',
                'senderId': 'user-1',
                'isBot': true,
                'content': 'https://www.google.com/maps/place/mock-lunch',
                'ogpImageUrl': '   ',
                'ogpImageDescription': '  Mock Lunch  ',
                'createdAtUnixMs': '1000',
                'updatedAtUnixMs': '1000',
              },
            ],
          });
        },
      );
      final repository = ChatRepositoryImpl(apiService);

      final messages = await repository.listPartyMessages(
        partyId: 'party-1',
        currentUserId: 'user-1',
      );

      expect(messages, hasLength(1));
      expect(messages.single.isBot, isTrue);
      expect(messages.single.isMine, isFalse);
      expect(messages.single.ogpImageUrl, isNull);
      expect(messages.single.ogpImageDescription, 'Mock Lunch');
    });

    test('listPartyParticipantsでレスポンスのusersをChatParticipantへ変換できる', () async {
      final apiService = FakeChatApiService(
        listPartyParticipantsHandler: (request) async {
          expect(request.partyId, 'party-1');

          return _listPartyParticipantsResponseFromProto3Json({
            'users': [
              {
                'id': 'user-1',
                'name': 'Taro',
                'avatarUrl': 'https://example.com/avatars/taro.png',
              },
              {
                'id': 'user-2',
                'name': 'Hanako',
              },
            ],
          });
        },
      );
      final repository = ChatRepositoryImpl(apiService);

      final participants = await repository.listPartyParticipants(
        partyId: 'party-1',
      );

      expect(
        participants,
        const <ChatParticipant>[
          ChatParticipant(
            userId: 'user-1',
            name: 'Taro',
            avatarImageUrl: 'https://example.com/avatars/taro.png',
          ),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
    });

    test('sendPartyMessageでrequestを送り、確定メッセージを返す', () async {
      final apiService = FakeChatApiService(
        sendPartyMessageHandler: (request) async {
          expect(request.partyId, 'party-1');
          expect(request.content, 'ランチ行きましょう');

          return _sendPartyMessageResponseFromProto3Json({
            'message': {
              'id': 'message-9',
              'partyId': 'party-1',
              'senderId': 'user-1',
              'content': 'ランチ行きましょう',
              'createdAtUnixMs': '9000',
              'updatedAtUnixMs': '9000',
            },
          });
        },
      );
      final repository = ChatRepositoryImpl(apiService);

      final message = await repository.sendPartyMessage(
        partyId: 'party-1',
        content: 'ランチ行きましょう',
        currentUserId: 'user-1',
      );

      expect(
        message,
        ChatMessage(
          messageId: 'message-9',
          partyId: 'party-1',
          senderId: 'user-1',
          content: 'ランチ行きましょう',
          sentAt: DateTime.fromMillisecondsSinceEpoch(9000, isUtc: true),
          lastUpdatedAt: DateTime.fromMillisecondsSinceEpoch(9000, isUtc: true),
          isMine: true,
        ),
      );
    });

    test('watchMyMessageEventsでstreamの各イベントをChatMessageへ変換できる', () async {
      final apiService = FakeChatApiService(
        subscribeMyMessageEventsHandler: (request) {
          expect(request, isA<SubscribeMyMessageEventsRequest>());

          return Stream<PartyMessageEvent>.fromIterable([
            _partyMessageEventFromProto3Json({
              'message': {
                'id': 'message-1',
                'partyId': 'party-1',
                'senderId': 'user-2',
                'content': 'よろしくお願いします',
                'createdAtUnixMs': '1000',
                'updatedAtUnixMs': '1000',
              },
            }),
            _partyMessageEventFromProto3Json({
              'message': {
                'id': 'message-2',
                'partyId': 'party-1',
                'senderId': 'user-1',
                'content': 'こちらこそ',
                'createdAtUnixMs': '2000',
                'updatedAtUnixMs': '2000',
              },
            }),
          ]);
        },
      );
      final repository = ChatRepositoryImpl(apiService);

      final messages = await repository
          .watchMyMessageEvents(currentUserId: 'user-1')
          .toList();

      expect(messages.map((message) => message.messageId), [
        'message-1',
        'message-2',
      ]);
      expect(messages.map((message) => message.isMine), [false, true]);
      expect(
        apiService.lastSubscribeMyMessageEventsRequest,
        isA<SubscribeMyMessageEventsRequest>(),
      );
    });

    test('watchMyMessageEventsの購読cancelでstreaming RPCをabortする', () async {
      final messageEventsController = StreamController<PartyMessageEvent>();
      addTearDown(messageEventsController.close);
      final apiService = FakeChatApiService(
        subscribeMyMessageEventsHandler: (_) {
          return messageEventsController.stream;
        },
      );
      final repository = ChatRepositoryImpl(apiService);

      final subscription = repository
          .watchMyMessageEvents(currentUserId: 'user-1')
          .listen((_) {});
      final signal = apiService.lastSubscribeMyMessageEventsSignal;

      expect(signal, isNotNull);

      await subscription.cancel();

      await expectLater(
        signal!.future,
        completion(
          isA<connect.ConnectException>().having(
            (exception) => exception.code,
            'code',
            connect.Code.canceled,
          ),
        ),
      );
    });
  });

  group('異常系', () {
    test('listPartyMessagesでConnectExceptionをAppExceptionへ変換する', () async {
      final apiService = FakeChatApiService(
        listPartyMessagesHandler: (_) async {
          throw connect.ConnectException(
            connect.Code.unavailable,
            'chat unavailable',
          );
        },
      );
      final repository = ChatRepositoryImpl(apiService);

      await expectLater(
        repository.listPartyMessages(
          partyId: 'party-1',
          currentUserId: 'user-1',
        ),
        throwsA(
          isA<NetworkException>().having(
            (exception) => exception.message,
            'message',
            'chat unavailable',
          ),
        ),
      );
    });

    test('sendPartyMessageでmessage未設定ならValidationExceptionを投げる', () async {
      final apiService = FakeChatApiService(
        sendPartyMessageHandler: (_) async => SendPartyMessageResponse(),
      );
      final repository = ChatRepositoryImpl(apiService);

      await expectLater(
        repository.sendPartyMessage(
          partyId: 'party-1',
          content: 'ランチ行きましょう',
          currentUserId: 'user-1',
        ),
        throwsA(
          isA<ValidationException>().having(
            (exception) => exception.message,
            'message',
            'SendPartyMessageResponse.message must be set',
          ),
        ),
      );
    });

    test(
      'watchMyMessageEventsでstreamのConnectExceptionをAppExceptionへ変換する',
      () async {
        final apiService = FakeChatApiService(
          subscribeMyMessageEventsHandler: (_) {
            return Stream<PartyMessageEvent>.error(
              connect.ConnectException(connect.Code.unavailable, 'stream down'),
            );
          },
        );
        final repository = ChatRepositoryImpl(apiService);

        await expectLater(
          repository.watchMyMessageEvents(currentUserId: 'user-1'),
          emitsError(
            isA<NetworkException>().having(
              (exception) => exception.message,
              'message',
              'stream down',
            ),
          ),
        );
      },
    );

    test(
      'watchMyMessageEventsで購読開始時のConnectExceptionをAppExceptionへ変換する',
      () async {
        final apiService = FakeChatApiService(
          subscribeMyMessageEventsHandler: (_) {
            throw connect.ConnectException(
              connect.Code.unavailable,
              'subscribe failed',
            );
          },
        );
        final repository = ChatRepositoryImpl(apiService);

        await expectLater(
          repository.watchMyMessageEvents(currentUserId: 'user-1'),
          emitsError(
            isA<NetworkException>().having(
              (exception) => exception.message,
              'message',
              'subscribe failed',
            ),
          ),
        );
      },
    );

    test('watchMyMessageEventsでmessage未設定ならValidationExceptionを投げる', () async {
      final apiService = FakeChatApiService(
        subscribeMyMessageEventsHandler: (_) {
          return Stream<PartyMessageEvent>.value(PartyMessageEvent());
        },
      );
      final repository = ChatRepositoryImpl(apiService);

      await expectLater(
        repository.watchMyMessageEvents(currentUserId: 'user-1'),
        emitsError(
          isA<ValidationException>().having(
            (exception) => exception.message,
            'message',
            'PartyMessageEvent.message must be set',
          ),
        ),
      );
    });
  });
}

ListPartyMessagesResponse _listPartyMessagesResponseFromProto3Json(
  Map<String, Object?> json,
) {
  final response = ListPartyMessagesResponse();
  response.mergeFromProto3Json(json);
  return response;
}

ListPartyParticipantsResponse _listPartyParticipantsResponseFromProto3Json(
  Map<String, Object?> json,
) {
  final response = ListPartyParticipantsResponse();
  response.mergeFromProto3Json(json);
  return response;
}

SendPartyMessageResponse _sendPartyMessageResponseFromProto3Json(
  Map<String, Object?> json,
) {
  final response = SendPartyMessageResponse();
  response.mergeFromProto3Json(json);
  return response;
}

PartyMessageEvent _partyMessageEventFromProto3Json(
  Map<String, Object?> json,
) {
  final event = PartyMessageEvent();
  event.mergeFromProto3Json(json);
  return event;
}

final class FakeChatApiService implements ChatApiService {
  FakeChatApiService({
    this.sendPartyMessageHandler,
    this.listPartyMessagesHandler,
    this.listPartyParticipantsHandler,
    this.subscribeMyMessageEventsHandler,
  });

  final Future<SendPartyMessageResponse> Function(
    SendPartyMessageRequest request,
  )?
  sendPartyMessageHandler;
  final Future<ListPartyMessagesResponse> Function(
    ListPartyMessagesRequest request,
  )?
  listPartyMessagesHandler;
  final Future<ListPartyParticipantsResponse> Function(
    ListPartyParticipantsRequest request,
  )?
  listPartyParticipantsHandler;
  final Stream<PartyMessageEvent> Function(
    SubscribeMyMessageEventsRequest request,
  )?
  subscribeMyMessageEventsHandler;

  SendPartyMessageRequest? lastSendPartyMessageRequest;
  ListPartyMessagesRequest? lastListPartyMessagesRequest;
  ListPartyParticipantsRequest? lastListPartyParticipantsRequest;
  SubscribeMyMessageEventsRequest? lastSubscribeMyMessageEventsRequest;
  connect.AbortSignal? lastSubscribeMyMessageEventsSignal;

  @override
  Future<SendPartyMessageResponse> sendPartyMessage(
    SendPartyMessageRequest request,
  ) {
    lastSendPartyMessageRequest = request;

    final handler = sendPartyMessageHandler;
    if (handler == null) {
      throw UnimplementedError('sendPartyMessageHandler is not set');
    }

    return handler(request);
  }

  @override
  Future<ListPartyMessagesResponse> listPartyMessages(
    ListPartyMessagesRequest request,
  ) {
    lastListPartyMessagesRequest = request;

    final handler = listPartyMessagesHandler;
    if (handler == null) {
      throw UnimplementedError('listPartyMessagesHandler is not set');
    }

    return handler(request);
  }

  @override
  Future<ListPartyParticipantsResponse> listPartyParticipants(
    ListPartyParticipantsRequest request,
  ) {
    lastListPartyParticipantsRequest = request;

    final handler = listPartyParticipantsHandler;
    if (handler == null) {
      throw UnimplementedError('listPartyParticipantsHandler is not set');
    }

    return handler(request);
  }

  @override
  Stream<PartyMessageEvent> subscribeMyMessageEvents(
    SubscribeMyMessageEventsRequest request, {
    connect.AbortSignal? signal,
  }) {
    lastSubscribeMyMessageEventsRequest = request;
    lastSubscribeMyMessageEventsSignal = signal;

    final handler = subscribeMyMessageEventsHandler;
    if (handler == null) {
      throw UnimplementedError('subscribeMyMessageEventsHandler is not set');
    }

    return handler(request);
  }
}
