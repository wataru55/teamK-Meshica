import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_lifecycle.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_state.dart';

void main() {
  group('MessageEventsController', () {
    late FakeChatRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = FakeChatRepository();
      container = ProviderContainer(
        overrides: [
          chatRepositoryProvider.overrideWithValue(repository),
          currentUserIdProvider.overrideWithValue('user-1'),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await repository.close();
    });

    group('正常系', () {
      test('current userがあれば購読を開始してeventをstateへ流す', () async {
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        expect(repository.watchMyMessageEventsCallCount, 1);
        expect(
          container.read(messageEventsControllerProvider).status,
          MessageEventsStatus.connected,
        );

        repository.addEvent(_message(messageId: 'message-1'));
        await _waitForMessageEventsState(
          container,
          (state) => state.eventSequence == 1,
        );

        final state = container.read(messageEventsControllerProvider);
        expect(state.latestMessage?.messageId, 'message-1');
        expect(state.status, MessageEventsStatus.connected);
      });

      test('current userがなければ購読を開始しない', () {
        final unauthenticatedContainer = ProviderContainer(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue(null),
          ],
        );
        addTearDown(unauthenticatedContainer.dispose);

        final subscription = _keepAliveController(unauthenticatedContainer);
        addTearDown(subscription.close);

        expect(repository.watchMyMessageEventsCallCount, 0);
        expect(
          unauthenticatedContainer.read(messageEventsControllerProvider).status,
          MessageEventsStatus.idle,
        );
      });

      test('streamが失敗したら再接続してevent受信を再開する', () async {
        final firstController = StreamController<ChatMessage>();
        final secondController = StreamController<ChatMessage>();
        repository.watchStreamFactory = () {
          return repository.watchMyMessageEventsCallCount == 0
              ? firstController.stream
              : secondController.stream;
        };
        addTearDown(firstController.close);
        addTearDown(secondController.close);
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        firstController.addError(const NetworkException(message: 'HTTP 504'));
        await _waitForMessageEventsState(
          container,
          (state) => state.status == MessageEventsStatus.reconnecting,
        );

        await Future<void>.delayed(
          const Duration(seconds: 1, milliseconds: 50),
        );
        expect(repository.watchMyMessageEventsCallCount, 2);

        secondController.add(_message(messageId: 'message-2'));
        await _waitForMessageEventsState(
          container,
          (state) => state.latestMessage?.messageId == 'message-2',
        );

        final state = container.read(messageEventsControllerProvider);
        expect(state.status, MessageEventsStatus.connected);
      });

      test('disposeで購読をcancelする', () async {
        final subscription = _keepAliveController(container);

        expect(repository.watchMyMessageEventsCallCount, 1);

        subscription.close();
        await container.pump();

        expect(repository.messageEventsCancelCount, 1);
      });

      test('session変更で既存購読をcancelしてidleへ戻る', () async {
        final sessionContainer = ProviderContainer(
          overrides: [chatRepositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(sessionContainer.dispose);
        final subscription = _keepAliveController(sessionContainer);
        addTearDown(subscription.close);

        sessionContainer
            .read(authSessionControllerProvider.notifier)
            .setSession(_loginSession(userId: 'user-1'));
        await _waitForMessageEventsState(
          sessionContainer,
          (state) => state.status == MessageEventsStatus.connected,
        );

        sessionContainer.read(authSessionControllerProvider.notifier).clear();
        await _waitForMessageEventsState(
          sessionContainer,
          (state) => state.status == MessageEventsStatus.idle,
        );

        expect(repository.messageEventsCancelCount, 1);
      });
    });
  });

  group('MessageEventsLifecycle', () {
    testWidgets('mounted中は共有購読providerを起動する', (tester) async {
      final repository = FakeChatRepository();
      addTearDown(repository.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: MessageEventsLifecycle(child: SizedBox.shrink()),
          ),
        ),
      );
      await tester.pump();

      expect(repository.watchMyMessageEventsCallCount, 1);
    });

    testWidgets('復帰時に既存購読が生きていれば張り直さない', (tester) async {
      final repository = FakeChatRepository();
      addTearDown(repository.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: MessageEventsLifecycle(child: SizedBox.shrink()),
          ),
        ),
      );
      await tester.pump();

      expect(repository.watchMyMessageEventsCallCount, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(repository.watchMyMessageEventsCallCount, 1);
    });

    testWidgets('復帰時に購読が切れていれば即時に張り直す', (tester) async {
      final repository = FakeChatRepository();
      final firstController = StreamController<ChatMessage>();
      final secondController = StreamController<ChatMessage>();
      addTearDown(repository.close);
      addTearDown(firstController.close);
      addTearDown(secondController.close);

      repository.watchStreamFactory = () {
        return repository.watchMyMessageEventsCallCount == 0
            ? firstController.stream
            : secondController.stream;
      };

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: MessageEventsLifecycle(child: SizedBox.shrink()),
          ),
        ),
      );
      await tester.pump();

      expect(repository.watchMyMessageEventsCallCount, 1);

      firstController.addError(const NetworkException(message: 'HTTP 504'));
      await tester.pump();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(repository.watchMyMessageEventsCallCount, 2);
    });
  });
}

ProviderSubscription<MessageEventsState> _keepAliveController(
  ProviderContainer container,
) {
  return container.listen(
    messageEventsControllerProvider,
    (_, _) {},
    fireImmediately: true,
  );
}

Future<void> _waitForMessageEventsState(
  ProviderContainer container,
  bool Function(MessageEventsState state) matcher,
) async {
  for (var i = 0; i < 120; i++) {
    final currentState = container.read(messageEventsControllerProvider);
    if (matcher(currentState)) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  fail('Timed out waiting for message events state.');
}

ChatMessage _message({
  required String messageId,
  String partyId = 'party-1',
}) {
  final timestamp = DateTime.utc(2026, 4, 24, 12);
  return ChatMessage(
    messageId: messageId,
    partyId: partyId,
    senderId: 'user-2',
    content: 'こんにちは',
    sentAt: timestamp,
    lastUpdatedAt: timestamp,
    isMine: false,
  );
}

LoginSession _loginSession({required String userId}) {
  return LoginSession(
    userId: userId,
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
    accessTokenExpiresAt: DateTime.utc(2026, 4, 30),
    tokenEndpoint: Uri.parse('https://example.com/token'),
    clientId: 'client-id',
  );
}

final class FakeChatRepository implements ChatRepository {
  FakeChatRepository() {
    _messageEventsController = StreamController<ChatMessage>.broadcast(
      onCancel: () {
        messageEventsCancelCount += 1;
      },
    );
  }

  late final StreamController<ChatMessage> _messageEventsController;
  Stream<ChatMessage> Function()? watchStreamFactory;
  int watchMyMessageEventsCallCount = 0;
  int messageEventsCancelCount = 0;

  void addEvent(ChatMessage message) {
    _messageEventsController.add(message);
  }

  Future<void> close() {
    return _messageEventsController.close();
  }

  @override
  Future<List<ChatMessage>> listPartyMessages({
    required String partyId,
    required String currentUserId,
    int limit = 50,
    String? beforeMessageId,
  }) {
    throw UnimplementedError('listPartyMessages is not used in this test');
  }

  @override
  Future<List<ChatParticipant>> listPartyParticipants({
    required String partyId,
  }) {
    throw UnimplementedError('listPartyParticipants is not used in this test');
  }

  @override
  Future<ChatMessage> sendPartyMessage({
    required String partyId,
    required String content,
    required String currentUserId,
  }) {
    throw UnimplementedError('sendPartyMessage is not used in this test');
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({required String currentUserId}) {
    final streamFactory = watchStreamFactory;
    final stream = streamFactory?.call() ?? _messageEventsController.stream;
    watchMyMessageEventsCallCount += 1;
    return stream;
  }
}
