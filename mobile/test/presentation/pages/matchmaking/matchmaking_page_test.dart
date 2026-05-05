import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/presentation/components/circular_icon_badge.dart';
import 'package:meshica_mobile_app/presentation/components/circular_icon_button.dart';
import 'package:meshica_mobile_app/presentation/components/error_state_view.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_navigator.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_state.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/ui/matchmaking_page.dart';
import '../../../test_i18n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MatchmakingPage', () {
    testWidgets('初期表示で Searching とキャンセルが見える', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.searching,
                currentUserId: 'user-1',
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(
              _RecordingMatchmakingPageNavigator(),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('Searching'), findsOneWidget);
      expect(find.bySemanticsLabel('Searching...'), findsOneWidget);
      expect(find.text('キャンセル'), findsOneWidget);
      expect(find.text('グループチャットへ'), findsNothing);
      expect(find.byType(CircularIconBadge), findsOneWidget);
      expect(find.byType(CircularIconButton), findsNothing);
    });

    testWidgets('Searching の文字は固定しドットだけ上下に動く', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.searching,
                currentUserId: 'user-1',
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(
              _RecordingMatchmakingPageNavigator(),
            ),
          ],
        ),
      );
      await tester.pump();

      final searchingTop = tester.getTopLeft(find.text('Searching')).dy;
      final dotTop = tester
          .getTopLeft(find.byKey(const ValueKey('matchmaking-searching-dot-0')))
          .dy;

      await tester.pump(const Duration(milliseconds: 350));

      expect(tester.getTopLeft(find.text('Searching')).dy, searchingTop);
      expect(
        tester
            .getTopLeft(
              find.byKey(const ValueKey('matchmaking-searching-dot-0')),
            )
            .dy,
        lessThan(dotTop),
      );
    });

    testWidgets('locationRequired で位置情報必須のホーム導線が出る', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.locationRequired,
                error: PermissionException(
                  message: 'device location permission required',
                ),
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(
              _RecordingMatchmakingPageNavigator(),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(find.text('位置情報が必要です'), findsOneWidget);
      expect(
        find.text('近くのメンバーとマッチングするため、位置情報を許可してからもう一度お試しください。'),
        findsOneWidget,
      );
      expect(find.text('キャンセル'), findsNothing);
      expect(find.widgetWithText(PrimaryButton, 'ホームへ戻る'), findsOneWidget);
    });

    testWidgets('locationFailure で現在地取得失敗のホーム導線が出る', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.locationFailure,
                error: DeviceLocationException(
                  reason: DeviceLocationFailureReason.serviceDisabled,
                  message: 'device location service disabled',
                ),
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(
              _RecordingMatchmakingPageNavigator(),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(find.text('現在地を取得できませんでした'), findsOneWidget);
      expect(
        find.text('端末の位置情報サービスを有効にしてから、もう一度お試しください。'),
        findsOneWidget,
      );
      expect(find.text('キャンセル'), findsNothing);
      expect(find.widgetWithText(PrimaryButton, 'ホームへ戻る'), findsOneWidget);
    });

    testWidgets('戻る操作を許可しない', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.searching,
                currentUserId: 'user-1',
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(
              _RecordingMatchmakingPageNavigator(),
            ),
          ],
        ),
      );
      await tester.pump();

      final popScope = tester.widget<PopScope<Object?>>(
        find.byWidgetPredicate((widget) => widget is PopScope<Object?>),
      );
      expect(popScope.canPop, isFalse);
    });

    testWidgets('resolvingMatch 中はキャンセルが消え chat ボタンはまだ出ない', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.resolvingMatch,
                partyId: 'party-1',
                currentUserId: 'user-1',
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(
              _RecordingMatchmakingPageNavigator(),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('Searching'), findsOneWidget);
      expect(find.bySemanticsLabel('Searching...'), findsOneWidget);
      expect(find.text('キャンセル'), findsNothing);
      expect(find.text('グループチャットへ'), findsNothing);
    });

    testWidgets('matched で Matched!! とグループチャットへが出る', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.matched,
                partyId: 'party-1',
                currentUserId: 'user-1',
                participants: _participants,
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(
              _RecordingMatchmakingPageNavigator(),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2300));

      expect(find.text('Matched!!'), findsOneWidget);
      expect(find.text('グループチャットへ'), findsOneWidget);
      expect(find.text('キャンセル'), findsNothing);
    });

    testWidgets('chat ボタン押下で GroupChatRoute 用の partyId が発火する', (tester) async {
      final navigator = _RecordingMatchmakingPageNavigator();

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.matched,
                partyId: 'party-1',
                currentUserId: 'user-1',
                participants: _participants,
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(navigator),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2300));

      await tester.tap(
        find.widgetWithText(ElevatedButton, 'グループチャットへ'),
      );
      await tester.pump();

      expect(navigator.openedPartyId, 'party-1');
    });

    testWidgets('error で ErrorStateView とホーム導線が出る', (tester) async {
      final navigator = _RecordingMatchmakingPageNavigator();

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.error,
                error: FormatException('start failed'),
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(navigator),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(find.text('予期しないエラーが発生しました'), findsOneWidget);
      expect(find.text('しばらくしてから、もう一度お試しください。'), findsOneWidget);
      expect(find.widgetWithText(PrimaryButton, 'ホームへ戻る'), findsOneWidget);
      expect(find.widgetWithText(PrimaryButton, '再試行'), findsNothing);
    });

    testWidgets('通信 error でタイムアウト文言が出る', (tester) async {
      final navigator = _RecordingMatchmakingPageNavigator();

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.error,
                error: NetworkException(message: 'HTTP 504'),
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(navigator),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(find.text('接続がタイムアウトしました'), findsOneWidget);
      expect(
        find.text('待機中の接続が時間切れになりました。ホームに戻って、もう一度お試しください。'),
        findsOneWidget,
      );
      expect(find.widgetWithText(PrimaryButton, 'ホームへ戻る'), findsOneWidget);
    });
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.overrides});

  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return buildLocalizedTestApp(
      overrides: overrides,
      child: const MatchmakingPage(),
    );
  }
}

final class _RecordingMatchmakingPageNavigator
    implements MatchmakingPageNavigator {
  int homeCalls = 0;
  String? openedPartyId;

  @override
  void goHome() {
    homeCalls += 1;
  }

  @override
  void openGroupChat({required String partyId}) {
    openedPartyId = partyId;
  }
}

const _participants = [
  MatchedPartyParticipant(userId: 'user-1', name: 'Taro'),
  MatchedPartyParticipant(userId: 'user-2', name: 'Hanako'),
  MatchedPartyParticipant(userId: 'user-3', name: 'Jiro'),
  MatchedPartyParticipant(userId: 'user-4', name: 'Saburo'),
];
