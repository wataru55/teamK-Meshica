import 'dart:async';

import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'home_page_state.dart';

part 'home_page_controller.g.dart';

const _overallStatusReconnectDelay = Duration(seconds: 1);
const _activityStatusReconnectDelay = Duration(seconds: 1);

/// `HomePage` の初期ロード、待機人数購読、再試行を扱う controller です。
@riverpod
class HomePageController extends _$HomePageController {
  StreamSubscription<UserActivityStatus>? _activityStatusSubscription;
  StreamSubscription<OverallMatchingStatus>? _overallStatusSubscription;
  Timer? _activityStatusReconnectTimer;
  Timer? _overallStatusReconnectTimer;
  Completer<UserActivityStatus>? _initialActivityStatusCompleter;
  Completer<OverallMatchingStatus>? _initialOverallStatusCompleter;
  UserActivityStatus? _latestActivityStatus;
  OverallMatchingStatus? _latestOverallStatus;
  HomePageState? _latestLoadedState;
  var _isLoadingInFlight = false;

  @override
  AsyncValue<HomePageState> build() {
    ref.onDispose(() {
      _activityStatusReconnectTimer?.cancel();
      _activityStatusReconnectTimer = null;
      _overallStatusReconnectTimer?.cancel();
      _overallStatusReconnectTimer = null;
      final initialActivityStatusCompleter = _initialActivityStatusCompleter;
      if (initialActivityStatusCompleter != null &&
          !initialActivityStatusCompleter.isCompleted) {
        initialActivityStatusCompleter.completeError(
          const RequestCanceledException(
            message: 'home page controller disposed',
          ),
          StackTrace.current,
        );
      }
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
      final activityStatusSubscription = _activityStatusSubscription;
      if (activityStatusSubscription != null) {
        unawaited(activityStatusSubscription.cancel());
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
    _activityStatusReconnectTimer?.cancel();
    _activityStatusReconnectTimer = null;
    _overallStatusReconnectTimer?.cancel();
    _overallStatusReconnectTimer = null;
    await _activityStatusSubscription?.cancel();
    await _overallStatusSubscription?.cancel();
    _activityStatusSubscription = null;
    _overallStatusSubscription = null;
    _latestActivityStatus = null;
    _latestOverallStatus = null;
    _latestLoadedState = null;

    try {
      final initialActivityStatusCompleter = Completer<UserActivityStatus>();
      final initialOverallStatusCompleter = Completer<OverallMatchingStatus>();
      _initialActivityStatusCompleter = initialActivityStatusCompleter;
      _initialOverallStatusCompleter = initialOverallStatusCompleter;
      _subscribeToActivityStatus(
        initialActivityStatusCompleter: initialActivityStatusCompleter,
      );
      _subscribeToOverallStatus(
        initialOverallStatusCompleter: initialOverallStatusCompleter,
      );
      final initialValues = await Future.wait<Object>([
        initialActivityStatusCompleter.future,
        initialOverallStatusCompleter.future,
      ], eagerError: true);
      final activityStatus =
          _latestActivityStatus ?? (initialValues[0] as UserActivityStatus);
      final overallStatus =
          _latestOverallStatus ?? (initialValues[1] as OverallMatchingStatus);
      final nextState = HomePageState(
        activityStatus: activityStatus,
        overallStatus: overallStatus,
      );
      _latestLoadedState = nextState;
      return nextState;
    } on Exception {
      _activityStatusReconnectTimer?.cancel();
      _activityStatusReconnectTimer = null;
      _overallStatusReconnectTimer?.cancel();
      _overallStatusReconnectTimer = null;
      await _activityStatusSubscription?.cancel();
      await _overallStatusSubscription?.cancel();
      _activityStatusSubscription = null;
      _overallStatusSubscription = null;
      rethrow;
    } finally {
      _initialActivityStatusCompleter = null;
      _initialOverallStatusCompleter = null;
    }
  }

  /// activity stream の購読を開始し、初回値が必要なら completer へ返します。
  void _subscribeToActivityStatus({
    Completer<UserActivityStatus>? initialActivityStatusCompleter,
  }) {
    _activityStatusSubscription = ref
        .read(watchMyActivityStatusUseCaseProvider)
        .execute()
        .listen(
          (activityStatus) => _handleActivityStatusData(
            activityStatus,
            initialActivityStatusCompleter: initialActivityStatusCompleter,
          ),
          onError: (Object error, StackTrace stackTrace) {
            final isInitialLoad =
                initialActivityStatusCompleter != null &&
                !initialActivityStatusCompleter.isCompleted;
            if (isInitialLoad) {
              initialActivityStatusCompleter.completeError(error, stackTrace);
              return;
            }

            _scheduleActivityStatusReconnect();
          },
          onDone: () {
            final isInitialLoad =
                initialActivityStatusCompleter != null &&
                !initialActivityStatusCompleter.isCompleted;
            if (isInitialLoad) {
              initialActivityStatusCompleter.completeError(
                const NetworkException(
                  message: 'activity status stream closed',
                ),
                StackTrace.current,
              );
              return;
            }

            _scheduleActivityStatusReconnect();
          },
        );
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

  /// 受信した activity 状態を保持し、表示済み state があれば差し替えます。
  void _handleActivityStatusData(
    UserActivityStatus activityStatus, {
    Completer<UserActivityStatus>? initialActivityStatusCompleter,
  }) {
    if (!ref.mounted) {
      return;
    }

    _latestActivityStatus = activityStatus;

    if (initialActivityStatusCompleter != null &&
        !initialActivityStatusCompleter.isCompleted) {
      initialActivityStatusCompleter.complete(activityStatus);
    }

    final currentState = state.asData?.value;
    if (currentState == null) {
      return;
    }

    final nextState = currentState.copyWith(
      activityStatus: activityStatus,
      isActivityStatusReconnecting: false,
    );
    _latestLoadedState = nextState;
    state = AsyncValue.data(nextState);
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
    late final Timer reconnectTimer;
    reconnectTimer = Timer(
      _overallStatusReconnectDelay,
      () async {
        if (!ref.mounted || _overallStatusReconnectTimer != reconnectTimer) {
          return;
        }

        await _overallStatusSubscription?.cancel();
        if (!ref.mounted || _overallStatusReconnectTimer != reconnectTimer) {
          return;
        }

        _overallStatusReconnectTimer = null;
        _overallStatusSubscription = null;
        _subscribeToOverallStatus();
      },
    );
    _overallStatusReconnectTimer = reconnectTimer;
  }

  /// 初回表示後の activity stream 切断時に再接続状態へ切り替え、再購読を予約します。
  void _scheduleActivityStatusReconnect() {
    if (!ref.mounted) {
      return;
    }

    final currentState = _latestLoadedState;
    if (currentState != null) {
      final reconnectingState = currentState.copyWith(
        isActivityStatusReconnecting: true,
      );
      _latestLoadedState = reconnectingState;
      state = AsyncValue.data(reconnectingState);
    }

    _activityStatusReconnectTimer?.cancel();
    late final Timer reconnectTimer;
    reconnectTimer = Timer(
      _activityStatusReconnectDelay,
      () async {
        if (!ref.mounted || _activityStatusReconnectTimer != reconnectTimer) {
          return;
        }

        await _activityStatusSubscription?.cancel();
        if (!ref.mounted || _activityStatusReconnectTimer != reconnectTimer) {
          return;
        }

        _activityStatusReconnectTimer = null;
        _activityStatusSubscription = null;
        _subscribeToActivityStatus();
      },
    );
    _activityStatusReconnectTimer = reconnectTimer;
  }
}
