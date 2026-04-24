import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/repository_interface/history_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/history/state/history_page_controller.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<HistoryRepository>()])
import 'history_page_controller_test.mocks.dart';

void main() {
  late DebugPrintCallback originalDebugPrint;
  late List<String> debugLogs;

  setUp(() {
    originalDebugPrint = debugPrint;
    debugLogs = <String>[];
    debugPrint = (message, {wrapWidth}) {
      if (message != null) {
        debugLogs.add(message);
      }
    };
  });

  tearDown(() {
    debugPrint = originalDebugPrint;
  });

  group('正常系', () {
    test('初回build時に履歴一覧を取得する', () async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenAnswer(
        (_) async => _firstHistories,
      );
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final state = await container.read(historyPageControllerProvider.future);

      expect(state, _firstHistories);
      verify(repository.listHistorySummaries()).called(1);
    });

    test('refreshで履歴一覧を再取得する', () async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      when(repository.listHistorySummaries()).thenAnswer((_) async {
        callCount += 1;
        return callCount == 1 ? _firstHistories : _secondHistories;
      });
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container.read(historyPageControllerProvider.future);
      await container.read(historyPageControllerProvider.notifier).refresh();

      final currentState = container.read(historyPageControllerProvider);
      expect(currentState.asData?.value, _secondHistories);
      verify(repository.listHistorySummaries()).called(2);
    });

    test('refresh中に再度refreshしても再取得は1回だけ実行する', () async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      final refreshCompleter = Completer<List<HistorySummary>>();
      when(repository.listHistorySummaries()).thenAnswer((_) async {
        callCount += 1;
        if (callCount == 1) {
          return _firstHistories;
        }

        return refreshCompleter.future;
      });
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container.read(historyPageControllerProvider.future);

      final notifier = container.read(historyPageControllerProvider.notifier);
      final firstRefresh = notifier.refresh();
      final secondRefresh = notifier.refresh();

      expect(callCount, 2);

      refreshCompleter.complete(_secondHistories);
      await Future.wait([firstRefresh, secondRefresh]);

      final currentState = container.read(historyPageControllerProvider);
      expect(currentState.asData?.value, _secondHistories);
      verify(repository.listHistorySummaries()).called(2);
    });
  });

  group('異常系', () {
    test('初回取得失敗時にstatus codeをdebugPrintする', () async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenThrow(
        const NotFoundException(message: 'HTTP 404'),
      );
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(historyPageControllerProvider.future),
        throwsA(isA<NotFoundException>()),
      );

      final joinedLogs = debugLogs.join('\n');
      expect(joinedLogs, contains('HistoryPageController load failed'));
      expect(joinedLogs, contains('type: NotFoundException'));
      expect(joinedLogs, contains('statusCode: 404'));
      expect(joinedLogs, contains('message: HTTP 404'));
    });

    test('status codeがない失敗ではstatusCodeをdebugPrintしない', () async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenThrow(
        const NetworkException(message: 'raw socket error'),
      );
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(historyPageControllerProvider.future),
        throwsA(isA<NetworkException>()),
      );

      final joinedLogs = debugLogs.join('\n');
      expect(joinedLogs, contains('type: NetworkException'));
      expect(joinedLogs, contains('message: raw socket error'));
      expect(joinedLogs, isNot(contains('statusCode:')));
    });
  });
}

final _firstHistories = <HistorySummary>[
  HistorySummary(
    partyId: 'party-1',
    partyCreatedAt: DateTime(2026, 4, 23, 12),
    lastMessage: HistoryLastMessage(
      content: '最初のメッセージ',
      sentAt: DateTime(2026, 4, 23, 13),
    ),
  ),
];

final _secondHistories = <HistorySummary>[
  HistorySummary(
    partyId: 'party-2',
    partyCreatedAt: DateTime(2026, 4, 22, 12),
  ),
];
