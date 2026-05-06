import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/repository_interface/history_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';
import 'package:meshica_mobile_app/presentation/pages/history/ui/components/history_cell.dart';
import 'package:meshica_mobile_app/presentation/pages/history/ui/history_page.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../test_i18n.dart';

@GenerateNiceMocks([MockSpec<HistoryRepository>()])
import 'history_page_test.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('正常系', () {
    testWidgets('loading中はローディング表示が出て履歴セルは描画しない', (tester) async {
      final repository = MockHistoryRepository();
      final completer = Completer<List<HistorySummary>>();
      when(
        repository.listHistorySummaries(),
      ).thenAnswer((_) => completer.future);

      await tester.pumpWidget(
        _RouterTestApp(
          overrides: [historyRepositoryProvider.overrideWithValue(repository)],
        ),
      );
      await tester.pump();

      expect(find.text('マッチ履歴'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsNothing);
      expect(find.text('また行きましょう'), findsNothing);
    });

    testWidgets('success時に履歴セルを描画してpartyIdでチャット画面へ遷移する', (tester) async {
      final now = DateTime.now();
      final todayAtNoon = DateTime(now.year, now.month, now.day, 12);
      final todayAtOnePm = DateTime(now.year, now.month, now.day, 13);
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenAnswer(
        (_) async => <HistorySummary>[
          HistorySummary(
            partyId: 'party-1',
            partyCreatedAt: todayAtNoon,
            lastMessage: HistoryLastMessage(
              content: 'また行きましょう',
              sentAt: todayAtOnePm,
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        _RouterTestApp(
          overrides: [historyRepositoryProvider.overrideWithValue(repository)],
        ),
      );
      await _pumpHistoryPage(tester);

      expect(find.text('今日'), findsOneWidget);
      expect(find.text(now.day.toString().padLeft(2, '0')), findsOneWidget);
      expect(find.text('また行きましょう'), findsOneWidget);
      final badgeTop = tester.widget<Container>(
        find
            .ancestor(of: find.text('今日'), matching: find.byType(Container))
            .first,
      );
      expect(badgeTop.color, AppColorTokens.light.accent);

      await tester.tap(find.text('また行きましょう'));
      await _pumpHistoryPage(tester);

      expect(find.text('chat:party-1'), findsOneWidget);
    });

    testWidgets('success時は履歴セルのタップ領域が画面横幅いっぱいに広がる', (tester) async {
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });
      await tester.binding.setSurfaceSize(const Size(390, 844));

      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenAnswer(
        (_) async => <HistorySummary>[
          HistorySummary(
            partyId: 'party-1',
            partyCreatedAt: DateTime(2026, 4, 23, 12),
            lastMessage: HistoryLastMessage(
              content: 'また行きましょう',
              sentAt: DateTime(2026, 4, 23, 13),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        _RouterTestApp(
          overrides: [historyRepositoryProvider.overrideWithValue(repository)],
        ),
      );
      await _pumpHistoryPage(tester);

      final cellInkWell = find.descendant(
        of: find.byType(HistoryCell),
        matching: find.byType(InkWell),
      );

      expect(tester.getSize(cellInkWell).width, closeTo(390, 0.1));
    });

    testWidgets('lastMessage未設定時は案内文言を表示する', (tester) async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenAnswer(
        (_) async => <HistorySummary>[
          HistorySummary(
            partyId: 'party-1',
            partyCreatedAt: DateTime(2026, 4, 23, 12),
          ),
        ],
      );

      await tester.pumpWidget(
        _RouterTestApp(
          overrides: [historyRepositoryProvider.overrideWithValue(repository)],
        ),
      );
      await _pumpHistoryPage(tester);

      expect(find.text('チャットを開始しましょう！'), findsOneWidget);
      expect(find.text('今日'), findsNothing);
      expect(find.text('昨日'), findsNothing);
    });

    testWidgets('empty時は空状態の文言を表示する', (tester) async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenAnswer(
        (_) async => <HistorySummary>[],
      );

      await tester.pumpWidget(
        _RouterTestApp(
          overrides: [historyRepositoryProvider.overrideWithValue(repository)],
        ),
      );
      await _pumpHistoryPage(tester);

      expect(find.text('まだ履歴はありません'), findsOneWidget);
    });

    testWidgets('success時はpull-to-refreshで履歴一覧を再取得する', (tester) async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      final secondRequestCompleter = Completer<List<HistorySummary>>();
      when(repository.listHistorySummaries()).thenAnswer((_) async {
        callCount += 1;
        if (callCount == 1) {
          return <HistorySummary>[
            HistorySummary(
              partyId: 'party-1',
              partyCreatedAt: DateTime(2026, 4, 23, 12),
              lastMessage: HistoryLastMessage(
                content: '最初の履歴です',
                sentAt: DateTime(2026, 4, 23, 13),
              ),
            ),
          ];
        }

        return secondRequestCompleter.future;
      });

      await tester.pumpWidget(
        _RouterTestApp(
          overrides: [historyRepositoryProvider.overrideWithValue(repository)],
        ),
      );
      await _pumpHistoryPage(tester);

      expect(find.text('最初の履歴です'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);

      await _pullToRefresh(tester);

      expect(callCount, 2);

      secondRequestCompleter.complete(<HistorySummary>[
        HistorySummary(
          partyId: 'party-2',
          partyCreatedAt: DateTime(2026, 4, 22, 12),
          lastMessage: HistoryLastMessage(
            content: '更新後の履歴です',
            sentAt: DateTime(2026, 4, 22, 13),
          ),
        ),
      ]);
      await _pumpHistoryPage(tester);

      expect(find.text('更新後の履歴です'), findsOneWidget);
    });

    testWidgets('empty時もpull-to-refreshで履歴一覧を再取得する', (tester) async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      final secondRequestCompleter = Completer<List<HistorySummary>>();
      when(repository.listHistorySummaries()).thenAnswer((_) async {
        callCount += 1;
        if (callCount == 1) {
          return <HistorySummary>[];
        }

        return secondRequestCompleter.future;
      });

      await tester.pumpWidget(
        _RouterTestApp(
          overrides: [historyRepositoryProvider.overrideWithValue(repository)],
        ),
      );
      await _pumpHistoryPage(tester);

      expect(find.text('まだ履歴はありません'), findsOneWidget);

      await _pullToRefresh(tester);

      expect(callCount, 2);

      secondRequestCompleter.complete(<HistorySummary>[
        HistorySummary(
          partyId: 'party-3',
          partyCreatedAt: DateTime(2026, 4, 21, 12),
          lastMessage: HistoryLastMessage(
            content: '空状態から更新できました',
            sentAt: DateTime(2026, 4, 21, 13),
          ),
        ),
      ]);
      await _pumpHistoryPage(tester);

      expect(find.text('空状態から更新できました'), findsOneWidget);
    });
  });

  group('異常系', () {
    testWidgets('error時はエラー表示と再試行を出し再取得できる', (tester) async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      final secondRequestCompleter = Completer<List<HistorySummary>>();
      when(repository.listHistorySummaries()).thenAnswer((_) async {
        callCount += 1;
        if (callCount == 1) {
          throw const NetworkException(message: 'raw socket error');
        }

        return secondRequestCompleter.future;
      });

      await tester.pumpWidget(
        buildLocalizedTestApp(
          overrides: [historyRepositoryProvider.overrideWithValue(repository)],
          child: const HistoryPage(),
        ),
      );
      await _pumpHistoryPage(tester);
      await _pumpUntilFound(tester, find.byType(PrimaryButton));

      expect(find.byType(PrimaryButton), findsOneWidget);
      expect(
        find.text('ネットワーク接続を確認して、もう一度お試しください。'),
        findsOneWidget,
      );
      expect(find.byType(RefreshIndicator), findsNothing);
      expect(find.textContaining('NetworkException'), findsNothing);
      expect(find.textContaining('message: raw socket error'), findsNothing);
      expect(callCount, 1);

      final callCountBeforeRetry = callCount;
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();
      await _pumpUntilFound(tester, find.byType(CircularProgressIndicator));

      expect(callCount, callCountBeforeRetry + 1);
      expect(find.byType(RefreshIndicator), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PrimaryButton), findsNothing);

      secondRequestCompleter.complete(<HistorySummary>[
        HistorySummary(
          partyId: 'party-2',
          partyCreatedAt: DateTime(2026, 4, 22, 12),
          lastMessage: HistoryLastMessage(
            content: '再取得できました',
            sentAt: DateTime(2026, 4, 22, 13),
          ),
        ),
      ]);
      await _pumpHistoryPage(tester);

      expect(find.text('再取得できました'), findsOneWidget);
    });
  });
}

class _RouterTestApp extends StatelessWidget {
  _RouterTestApp({required this.overrides})
    : router = GoRouter(
        initialLocation: '/history',
        routes: [
          GoRoute(
            path: '/history',
            builder: (_, _) => const HistoryPage(),
          ),
          GoRoute(
            path: '/chat/:groupId',
            builder: (_, state) {
              final groupId = state.pathParameters['groupId']!;
              return Scaffold(
                body: Center(child: Text('chat:$groupId')),
              );
            },
          ),
        ],
      );

  final List<Override> overrides;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return buildLocalizedTestApp(
      addMaterialApp: false,
      overrides: overrides,
      child: Builder(
        builder: (context) {
          return MaterialApp.router(
            theme: AppTheme.light(),
            locale: TranslationProvider.of(context).flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            routerConfig: router,
          );
        },
      ),
    );
  }
}

Future<void> _pumpHistoryPage(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump();
}

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var index = 0; index < 20; index += 1) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
}

Future<void> _pullToRefresh(WidgetTester tester) async {
  final scrollable = find.descendant(
    of: find.byType(RefreshIndicator),
    matching: find.byType(Scrollable),
  );

  await tester.fling(scrollable.first, const Offset(0, 300), 1000);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}
