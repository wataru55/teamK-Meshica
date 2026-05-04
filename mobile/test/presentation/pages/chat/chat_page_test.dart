import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/model/topic_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/destination_recommendation_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/external_url_launcher_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/topic_recommendation_repository.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_list.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/page/chat_page.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';

import '../../../test_i18n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ChatPage', () {
    testWidgets('キーボード表示時に最新メッセージへ即時スクロールし直す', (
      WidgetTester tester,
    ) async {
      _configureSurfaceSize(tester);
      final repository = _FakeChatRepository(
        messages: List<ChatMessage>.generate(36, _message),
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      addTearDown(repository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      final position = _chatScrollPosition(tester);
      expect(_distanceToBottom(position), lessThan(1));

      await tester.tap(find.byType(TextFormField));
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();

      expect(_distanceToBottom(position), lessThan(1));
    });

    testWidgets('レコメンド導線の非表示アニメーション中も最新メッセージへ追従する', (
      WidgetTester tester,
    ) async {
      _configureSurfaceSize(tester);
      final repository = _FakeChatRepository(
        messages: List<ChatMessage>.generate(36, _message),
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      addTearDown(repository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      final position = _chatScrollPosition(tester);
      await tester.tap(find.byType(TextFormField));
      await tester.pump();

      for (var elapsedMs = 0; elapsedMs < 220; elapsedMs += 44) {
        await tester.pump(const Duration(milliseconds: 44));
        expect(_distanceToBottom(position), lessThan(1));
      }
    });

    testWidgets('入力中は左ボタンからキーボードを閉じられる', (WidgetTester tester) async {
      _configureSurfaceSize(tester);
      final repository = _FakeChatRepository(
        messages: List<ChatMessage>.generate(2, _message),
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      addTearDown(repository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextFormField));
      await tester.pump();

      expect(tester.testTextInput.isVisible, isTrue);
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
      await tester.pump();

      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('改行だけの入力はキーボードを閉じると空になる', (
      WidgetTester tester,
    ) async {
      _configureSurfaceSize(tester);
      final repository = _FakeChatRepository(
        messages: List<ChatMessage>.generate(2, _message),
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      addTearDown(repository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField), '\n\n');
      await tester.pump();

      expect(_inputText(tester), '\n\n');

      await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
      await tester.pump();

      expect(tester.testTextInput.isVisible, isFalse);
      expect(_inputText(tester), isEmpty);
    });

    testWidgets('テキストを含む複数行入力はキーボードを閉じても保持する', (
      WidgetTester tester,
    ) async {
      _configureSurfaceSize(tester);
      final repository = _FakeChatRepository(
        messages: List<ChatMessage>.generate(2, _message),
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      addTearDown(repository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      const message = 'こんにちは\nまたね';

      await tester.tap(find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField), message);
      await tester.pump();

      await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
      await tester.pump();

      expect(tester.testTextInput.isVisible, isFalse);
      expect(_inputText(tester), message);
    });

    testWidgets('入力中にチャット本文をタップするとキーボードを閉じられる', (
      WidgetTester tester,
    ) async {
      _configureSurfaceSize(tester);
      final repository = _FakeChatRepository(
        messages: List<ChatMessage>.generate(2, _message),
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      addTearDown(repository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextFormField));
      await tester.pump();

      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(_findSelectableText('メッセージ 0'));
      await tester.pump();

      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('チャット本文の余白タップでテキスト選択メニューを閉じる', (
      WidgetTester tester,
    ) async {
      _configureSurfaceSize(tester);
      final repository = _FakeChatRepository(
        messages: [_message(0)],
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      addTearDown(repository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.longPress(_findSelectableText('メッセージ 0'));
      await tester.pumpAndSettle();

      expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);

      final listRect = tester.getRect(find.byType(ChatMessageList));
      await tester.tapAt(Offset(listRect.center.dx, listRect.top + 16));
      await tester.pumpAndSettle();

      expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
    });

    testWidgets('メッセージ内URL押下時に外部URL起動へ渡す', (WidgetTester tester) async {
      _configureSurfaceSize(tester);
      final repository = _FakeChatRepository(
        messages: [
          _message(0).copyWith(content: 'https://example.com/lunch'),
        ],
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      final externalUrlLauncherRepository =
          _FakeExternalUrlLauncherRepository();
      addTearDown(repository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            externalUrlLauncherRepositoryProvider.overrideWithValue(
              externalUrlLauncherRepository,
            ),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      final text = tester.widget<SelectableText>(
        _findSelectableText('https://example.com/lunch'),
      );
      final rootSpan = text.textSpan!;
      final linkSpan = rootSpan.children!.single as TextSpan;
      final recognizer = linkSpan.recognizer! as TapGestureRecognizer;

      recognizer.onTap!();
      await tester.pump();

      expect(
        externalUrlLauncherRepository.openedUrls,
        [Uri.parse('https://example.com/lunch')],
      );
    });

    testWidgets('送信成功時に入力欄を空にしてキーボードを閉じる', (
      WidgetTester tester,
    ) async {
      _configureSurfaceSize(tester);
      final repository = _FakeChatRepository(
        messages: List<ChatMessage>.generate(2, _message),
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      addTearDown(repository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField), 'ランチ行きましょう');
      await tester.pump();

      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(tester.testTextInput.isVisible, isFalse);
      expect(_inputText(tester), isEmpty);
      expect(_findSelectableText('ランチ行きましょう'), findsOneWidget);
    });

    testWidgets('お店の再レコメンド押下で目的地レコメンドactionを1回だけ実行する', (
      WidgetTester tester,
    ) async {
      _configureSurfaceSize(tester);
      final chatRepository = _FakeChatRepository(
        messages: List<ChatMessage>.generate(2, _message),
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      final destinationRecommendationRepository =
          _FakeDestinationRecommendationRepository();
      final topicRecommendationRepository =
          _FakeTopicRecommendationRepository();
      addTearDown(chatRepository.close);
      addTearDown(destinationRecommendationRepository.close);
      addTearDown(topicRecommendationRepository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(chatRepository),
            destinationRecommendationRepositoryProvider.overrideWithValue(
              destinationRecommendationRepository,
            ),
            topicRecommendationRepositoryProvider.overrideWithValue(
              topicRecommendationRepository,
            ),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('お店の再レコメンド'));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('chat_recommendation_button_loading')),
        findsOneWidget,
      );

      await tester.tap(find.text('お店の再レコメンド'));
      await tester.pump();

      expect(destinationRecommendationRepository.callCount, 1);
      expect(destinationRecommendationRepository.lastPartyId, 'party-1');
      expect(topicRecommendationRepository.callCount, 0);

      destinationRecommendationRepository.add(
        DestinationRecommendationOutcome.succeeded,
      );
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(
        find.byKey(const ValueKey('chat_recommendation_button_loading')),
        findsNothing,
      );
    });

    testWidgets('話題のレコメンド押下で話題レコメンドactionを1回だけ実行する', (
      WidgetTester tester,
    ) async {
      _configureSurfaceSize(tester);
      final chatRepository = _FakeChatRepository(
        messages: List<ChatMessage>.generate(2, _message),
        participants: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      final destinationRecommendationRepository =
          _FakeDestinationRecommendationRepository();
      final topicRecommendationRepository =
          _FakeTopicRecommendationRepository();
      addTearDown(chatRepository.close);
      addTearDown(destinationRecommendationRepository.close);
      addTearDown(topicRecommendationRepository.close);

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            chatRepositoryProvider.overrideWithValue(chatRepository),
            destinationRecommendationRepositoryProvider.overrideWithValue(
              destinationRecommendationRepository,
            ),
            topicRecommendationRepositoryProvider.overrideWithValue(
              topicRecommendationRepository,
            ),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ChatPage(groupId: 'party-1'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('話題のレコメンド'));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('chat_recommendation_button_loading')),
        findsOneWidget,
      );

      await tester.tap(find.text('話題のレコメンド'));
      await tester.pump();

      expect(topicRecommendationRepository.callCount, 1);
      expect(topicRecommendationRepository.lastPartyId, 'party-1');
      expect(destinationRecommendationRepository.callCount, 0);

      topicRecommendationRepository.add(TopicRecommendationOutcome.succeeded);
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(
        find.byKey(const ValueKey('chat_recommendation_button_loading')),
        findsNothing,
      );
    });
  });
}

void _configureSurfaceSize(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(375, 667);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetViewInsets);
}

ScrollPosition _chatScrollPosition(WidgetTester tester) {
  final scrollable = find.descendant(
    of: find.byType(ChatMessageList),
    matching: find.byType(Scrollable),
  );

  return tester.state<ScrollableState>(scrollable.first).position;
}

double _distanceToBottom(ScrollPosition position) {
  return (position.pixels - position.minScrollExtent).abs();
}

String _inputText(WidgetTester tester) {
  final input = find.descendant(
    of: find.byType(TextFormField),
    matching: find.byType(EditableText),
  );

  return tester.widget<EditableText>(input).controller.text;
}

Finder _findSelectableText(String text) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is SelectableText &&
        (widget.data == text || widget.textSpan?.toPlainText() == text),
  );
}

ChatMessage _message(int index) {
  final sentAt = DateTime.utc(2026, 4, 24, 12, index);
  final senderId = index.isEven ? 'user-1' : 'user-2';

  return ChatMessage(
    messageId: 'message-$index',
    partyId: 'party-1',
    senderId: senderId,
    content: 'メッセージ $index',
    sentAt: sentAt,
    lastUpdatedAt: sentAt,
    isMine: senderId == 'user-1',
  );
}

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.overrides,
    required this.child,
  });

  final List<Override> overrides;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return buildLocalizedTestApp(
      overrides: overrides,
      child: child,
    );
  }
}

final class _FakeChatRepository implements ChatRepository {
  _FakeChatRepository({
    required this.messages,
    required this.participants,
  });

  final List<ChatMessage> messages;
  final List<ChatParticipant> participants;
  final StreamController<ChatMessage> _messageEventsController =
      StreamController<ChatMessage>.broadcast();

  Future<void> close() {
    return _messageEventsController.close();
  }

  @override
  Future<List<ChatMessage>> listPartyMessages({
    required String partyId,
    required String currentUserId,
    int limit = 50,
    String? beforeMessageId,
  }) async {
    return beforeMessageId == null ? messages : const <ChatMessage>[];
  }

  @override
  Future<List<ChatParticipant>> listPartyParticipants({
    required String partyId,
  }) async {
    return participants;
  }

  @override
  Future<ChatMessage> sendPartyMessage({
    required String partyId,
    required String content,
    required String currentUserId,
  }) async {
    final sentAt = DateTime.utc(2026, 4, 24, 13);

    return ChatMessage(
      messageId: 'sent-message',
      partyId: partyId,
      senderId: currentUserId,
      content: content,
      sentAt: sentAt,
      lastUpdatedAt: sentAt,
      isMine: true,
    );
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({required String currentUserId}) {
    return _messageEventsController.stream;
  }
}

final class _FakeExternalUrlLauncherRepository
    implements ExternalUrlLauncherRepository {
  final List<Uri> openedUrls = <Uri>[];

  @override
  Future<void> open(Uri url) async {
    openedUrls.add(url);
  }
}

final class _FakeDestinationRecommendationRepository
    implements DestinationRecommendationRepository {
  final StreamController<DestinationRecommendationOutcome> _controller =
      StreamController<DestinationRecommendationOutcome>.broadcast();

  int callCount = 0;
  String? lastPartyId;

  void add(DestinationRecommendationOutcome outcome) {
    _controller.add(outcome);
  }

  Future<void> close() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }

  @override
  Stream<DestinationRecommendationOutcome> requestDestinationRecommendation({
    required String partyId,
  }) {
    callCount += 1;
    lastPartyId = partyId;
    return _controller.stream;
  }
}

final class _FakeTopicRecommendationRepository
    implements TopicRecommendationRepository {
  final StreamController<TopicRecommendationOutcome> _controller =
      StreamController<TopicRecommendationOutcome>.broadcast();

  int callCount = 0;
  String? lastPartyId;

  void add(TopicRecommendationOutcome outcome) {
    _controller.add(outcome);
  }

  Future<void> close() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }

  @override
  Stream<TopicRecommendationOutcome> requestTopicRecommendation({
    required String partyId,
  }) {
    callCount += 1;
    lastPartyId = partyId;
    return _controller.stream;
  }
}
