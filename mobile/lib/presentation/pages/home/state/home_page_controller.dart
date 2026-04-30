import 'dart:async';

import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'home_page_state.dart';

part 'home_page_controller.g.dart';

const _overallStatusReconnectDelay = Duration(seconds: 1);

/// `HomePage` の初期ロード、待機人数購読、再試行を扱う controller です。
@riverpod
class HomePageController extends _$HomePageController {
  StreamSubscription<OverallMatchingStatus>? _overallStatusSubscription;
  Timer? _overallStatusReconnectTimer;
  Completer<OverallMatchingStatus>? _initialOverallStatusCompleter;
  OverallMatchingStatus? _latestOverallStatus;
  HomePageState? _latestLoadedState;
  var _isLoadingInFlight = false;

  @override
  AsyncValue<HomePageState> build() {
    ref.onDispose(() {
      _overallStatusReconnectTimer?.cancel();
      final initialOverallStatusCompleter = _initialOverallStatusCompleter;
      if (initialOverallStatusCompleter != null &&
          !initialOverallStatusCompleter.isCompleted) {
        initialOverallStatusCompleter.completeError(
          const RequestCanceledException(
            message: 'home page controller disposed',
          ),
          StackTrace.current,
        );
      }
      final subscription = _overallStatusSubscription;
      if (subscription != null) {
        unawaited(subscription.cancel());
      }
    });

    return const AsyncLoading<HomePageState>();
  }

  /// ホーム画面の初期ロードを開始します。
  Future<void> load() async {
    if (_isLoadingInFlight) {
      return;
    }

    _isLoadingInFlight = true;
    state = const AsyncLoading<HomePageState>();
    try {
      final nextState = await AsyncValue.guard(_load);
      if (!ref.mounted) {
        return;
      }

      state = nextState;
    } finally {
      _isLoadingInFlight = false;
    }
  }

  /// 画面の情報を再取得し、待機人数購読を張り直します。
  Future<void> retry() async {
    await load();
  }

  /// マッチメイキングキャンセル成功後、保持中の本人状態を待機なしへ同期します。
  void markMatchmakingCancelled() {
    final currentState = state.asData?.value ?? _latestLoadedState;
    if (currentState == null) {
      return;
    }

    final nextState = currentState.copyWith(
      activityStatus: currentState.activityStatus.copyWith(
        matchmakingStatus: MatchmakingStatus.none,
      ),
    );
    _latestLoadedState = nextState;
    state = AsyncValue.data(nextState);
  }

  /// 初回表示に必要な activity 状態と待機人数の初回値をまとめて取得します。
  Future<HomePageState> _load() async {
    _overallStatusReconnectTimer?.cancel();
    await _overallStatusSubscription?.cancel();
    _overallStatusSubscription = null;
    _latestOverallStatus = null;
    _latestLoadedState = null;

    try {
      final activityStatus = await ref
          .read(fetchMyActivityStatusUseCaseProvider)
          .execute();
      if (!ref.mounted) {
        throw const RequestCanceledException(
          message: 'home page controller disposed',
        );
      }

      final initialOverallStatusCompleter = Completer<OverallMatchingStatus>();
      _initialOverallStatusCompleter = initialOverallStatusCompleter;
      _subscribeToOverallStatus(
        initialOverallStatusCompleter: initialOverallStatusCompleter,
      );
      final overallStatus =
          _latestOverallStatus ?? await initialOverallStatusCompleter.future;
      final nextState = HomePageState(
        activityStatus: activityStatus,
        overallStatus: overallStatus,
      );
      _latestLoadedState = nextState;
      return nextState;
    } on Exception {
      _overallStatusReconnectTimer?.cancel();
      await _overallStatusSubscription?.cancel();
      _overallStatusSubscription = null;
      rethrow;
    } finally {
      _initialOverallStatusCompleter = null;
    }
  }

  /// 待機人数 stream の購読を開始し、初回値が必要なら completer へ返します。
  void _subscribeToOverallStatus({
    Completer<OverallMatchingStatus>? initialOverallStatusCompleter,
  }) {
    _overallStatusSubscription = ref
        .read(fetchOverallMatchingStatusUseCaseProvider)
        .execute()
        .listen(
          (overallStatus) => _handleOverallStatusData(
            overallStatus,
            initialOverallStatusCompleter: initialOverallStatusCompleter,
          ),
          onError: (Object error, StackTrace stackTrace) {
            final isInitialLoad =
                initialOverallStatusCompleter != null &&
                !initialOverallStatusCompleter.isCompleted;
            if (isInitialLoad) {
              initialOverallStatusCompleter.completeError(error, stackTrace);
              return;
            }

            _scheduleOverallStatusReconnect();
          },
          onDone: () {
            final isInitialLoad =
                initialOverallStatusCompleter != null &&
                !initialOverallStatusCompleter.isCompleted;
            if (isInitialLoad) {
              initialOverallStatusCompleter.completeError(
                const NetworkException(
                  message: 'overall matching status stream closed',
                ),
                StackTrace.current,
              );
              return;
            }

            _scheduleOverallStatusReconnect();
          },
        );
  }

  /// 受信した待機人数を保持し、表示済み state があれば差し替えます。
  void _handleOverallStatusData(
    OverallMatchingStatus overallStatus, {
    Completer<OverallMatchingStatus>? initialOverallStatusCompleter,
  }) {
    if (!ref.mounted) {
      return;
    }

    _latestOverallStatus = overallStatus;

    if (initialOverallStatusCompleter != null &&
        !initialOverallStatusCompleter.isCompleted) {
      initialOverallStatusCompleter.complete(overallStatus);
    }

    final currentState = state.asData?.value;
    if (currentState == null) {
      return;
    }

    final nextState = currentState.copyWith(
      overallStatus: overallStatus,
      isWaitingCountReconnecting: false,
    );
    _latestLoadedState = nextState;
    state = AsyncValue.data(nextState);
  }

  /// 初回表示後の stream 切断時に再接続状態へ切り替え、再購読を予約します。
  void _scheduleOverallStatusReconnect() {
    if (!ref.mounted) {
      return;
    }

    final currentState = _latestLoadedState;
    if (currentState != null) {
      final reconnectingState = currentState.copyWith(
        isWaitingCountReconnecting: true,
      );
      _latestLoadedState = reconnectingState;
      state = AsyncValue.data(reconnectingState);
    }

    _overallStatusReconnectTimer?.cancel();
    _overallStatusReconnectTimer = Timer(
      _overallStatusReconnectDelay,
      () async {
        if (!ref.mounted) {
          return;
        }

        await _overallStatusSubscription?.cancel();
        if (!ref.mounted) {
          return;
        }

        _overallStatusSubscription = null;
        _subscribeToOverallStatus();
      },
    );
  }
}
