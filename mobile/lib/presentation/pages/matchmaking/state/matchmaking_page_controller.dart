import 'dart:async';

import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/exception/network_exception_ex.dart';
import 'package:meshica_mobile_app/core/normalization/string_ex.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/home_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_navigator.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/image_preload/avatar_image_preloader.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_avatar_url_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'matchmaking_page_controller.g.dart';

const _startMatchmakingReconnectDelay = Duration(seconds: 1);

/// `MatchmakingPage` の開始・成立解決・キャンセル導線を扱う controller です。
@riverpod
class MatchmakingPageController extends _$MatchmakingPageController {
  StreamSubscription<String>? _startMatchmakingSubscription;
  Timer? _startMatchmakingReconnectTimer;
  String? _resolvedPartyId;
  bool _hasStarted = false;
  bool _isDisposed = false;

  @override
  MatchmakingPageState build() {
    ref.onDispose(() {
      _isDisposed = true;
      _startMatchmakingReconnectTimer?.cancel();
      unawaited(_startMatchmakingSubscription?.cancel());
    });

    final currentUserId = ref.read(currentUserIdProvider).trimmedNonEmptyOrNull;
    final currentUserAvatarUrl = ref
        .read(currentUserAvatarUrlProvider)
        .trimmedNonEmptyOrNull;

    if (!_hasStarted) {
      _hasStarted = true;
      unawaited(Future<void>.microtask(_startMatchmaking));
    }

    return MatchmakingPageState.initial(
      currentUserId: currentUserId,
      currentUserAvatarUrl: currentUserAvatarUrl,
    );
  }

  /// Searching 中の待機をキャンセルし、ホームへ戻ります。
  Future<void> cancelMatchmaking() async {
    final currentState = state;
    if (currentState.phase != MatchmakingPhase.searching ||
        currentState.isCancelling) {
      return;
    }

    _setState(currentState.copyWith(isCancelling: true, error: null));
    await _cancelStartMatchmakingSubscription();

    try {
      await Future<void>.sync(
        () => ref.read(cancelMatchmakingUseCaseProvider).execute(),
      );
    } on Exception catch (error) {
      _setError(error);
      return;
    }

    _setState(state.copyWith(isCancelling: false, error: null));
    _markHomeMatchmakingCancelled();
    ref.read(matchmakingPageNavigatorProvider).goHome();
  }

  /// Matched 状態のグループチャット導線を開きます。
  void openGroupChat() {
    final partyId = state.partyId;
    if (state.phase != MatchmakingPhase.matched || partyId == null) {
      return;
    }

    ref.read(matchmakingPageNavigatorProvider).openGroupChat(partyId: partyId);
  }

  /// Error 状態から必要なら待機をキャンセルし、ホームへ戻ります。
  Future<void> goHome() async {
    final currentState = state;
    if (currentState.isCancelling) {
      return;
    }

    if (_shouldCancelWaitingSessionBeforeGoHome(currentState)) {
      _setState(currentState.copyWith(isCancelling: true));
      await _cancelStartMatchmakingSubscription();

      try {
        await Future<void>.sync(
          () => ref.read(cancelMatchmakingUseCaseProvider).execute(),
        );
      } on Exception catch (error) {
        _setError(error);
        return;
      }

      _setState(state.copyWith(isCancelling: false, error: null));
      _markHomeMatchmakingCancelled();
    }

    ref.read(matchmakingPageNavigatorProvider).goHome();
  }

  bool _shouldCancelWaitingSessionBeforeGoHome(
    MatchmakingPageState currentState,
  ) {
    if (currentState.partyId != null) {
      return false;
    }

    return switch (currentState.phase) {
      MatchmakingPhase.error => true,
      MatchmakingPhase.locationRequired ||
      MatchmakingPhase.locationFailure => _hasHomeWaitingMatchmaking(),
      _ => false,
    };
  }

  bool _hasHomeWaitingMatchmaking() {
    if (!ref.exists(homePageControllerProvider)) {
      return false;
    }

    return ref
            .read(homePageControllerProvider)
            .asData
            ?.value
            .shouldRedirectToMatchmaking ??
        false;
  }

  void _markHomeMatchmakingCancelled() {
    if (!ref.exists(homePageControllerProvider)) {
      return;
    }

    ref.read(homePageControllerProvider.notifier).markMatchmakingCancelled();
  }

  Future<void> _startMatchmaking() async {
    _startMatchmakingReconnectTimer?.cancel();
    final location = await _fetchStartLocation();
    if (location == null || _isDisposed) {
      return;
    }

    _setState(
      state.copyWith(
        phase: MatchmakingPhase.searching,
        isCancelling: false,
        error: null,
      ),
    );

    final Stream<String> stream;
    try {
      stream = await Future<Stream<String>>.sync(
        () => ref.read(startMatchmakingUseCaseProvider).execute(location),
      );
    } on Exception catch (error) {
      _setError(error);
      return;
    }

    if (_isDisposed) {
      return;
    }

    _startMatchmakingSubscription = stream.listen(
      _handleResolvedPartyId,
      onError: (Object error, StackTrace stackTrace) {
        _startMatchmakingSubscription = null;
        if (_shouldReconnectStartMatchmaking(error)) {
          _scheduleStartMatchmakingReconnect();
          return;
        }

        _setError(error);
      },
      onDone: _handleStartMatchmakingDone,
      cancelOnError: true,
    );
  }

  Future<DeviceLocation?> _fetchStartLocation() async {
    if (state.phase != MatchmakingPhase.searching) {
      _setState(
        state.copyWith(
          phase: MatchmakingPhase.locationChecking,
          isCancelling: false,
          error: null,
        ),
      );
    }

    final DeviceLocationPermissionStatus permissionStatus;
    try {
      permissionStatus = await ref
          .read(checkDeviceLocationPermissionUseCaseProvider)
          .execute();
    } on Exception catch (error) {
      _setLocationRequired(error);
      return null;
    }

    switch (permissionStatus) {
      case DeviceLocationPermissionStatus.deniedForever:
      case DeviceLocationPermissionStatus.unableToDetermine:
        _setLocationRequired(
          PermissionException(
            message: 'device location permission required',
            cause: permissionStatus,
          ),
        );
        return null;
      case DeviceLocationPermissionStatus.denied:
      case DeviceLocationPermissionStatus.whileInUse:
      case DeviceLocationPermissionStatus.always:
        break;
    }

    try {
      return await ref
          .read(fetchCurrentDeviceLocationUseCaseProvider)
          .execute();
    } on DeviceLocationException catch (error) {
      _setLocationFailure(error);
      return null;
    } on Exception catch (error) {
      _setError(error);
      return null;
    }
  }

  void _handleResolvedPartyId(String partyId) {
    if (_resolvedPartyId != null) {
      return;
    }

    _resolvedPartyId = partyId;
    unawaited(_resolveMatchedParty(partyId));
  }

  Future<void> _resolveMatchedParty(String partyId) async {
    _setState(
      state.copyWith(
        phase: MatchmakingPhase.resolvingMatch,
        partyId: partyId,
        error: null,
      ),
    );
    await _cancelStartMatchmakingSubscription();

    late final MatchedParty matchedParty;
    try {
      matchedParty = await Future<MatchedParty>.sync(
        () =>
            ref.read(getMatchedPartyUseCaseProvider).execute(partyId: partyId),
      );
    } on Exception catch (error) {
      _setError(error);
      return;
    }

    if (_isDisposed) {
      return;
    }

    _setState(
      state.copyWith(
        phase: MatchmakingPhase.resolvingMatch,
        partyId: partyId,
        participants: matchedParty.participants,
        error: null,
      ),
    );

    final avatarUrls = matchedParty.participants
        .map((participant) => participant.avatarImageUrl)
        .whereType<String>()
        .toList(growable: false);
    await Future<void>.sync(
      () => ref
          .read(avatarImagePreloaderProvider)
          .preloadNetworkImages(avatarUrls),
    ).catchError((Object _, StackTrace _) {
      return;
    });

    if (_isDisposed) {
      return;
    }

    _setState(
      state.copyWith(
        phase: MatchmakingPhase.matched,
        partyId: partyId,
        participants: matchedParty.participants,
        error: null,
      ),
    );
  }

  Future<void> _cancelStartMatchmakingSubscription() async {
    _startMatchmakingReconnectTimer?.cancel();
    final subscription = _startMatchmakingSubscription;
    _startMatchmakingSubscription = null;
    await subscription?.cancel();
  }

  void _handleStartMatchmakingDone() {
    _startMatchmakingSubscription = null;
    if (_shouldReconnectStartMatchmaking()) {
      _scheduleStartMatchmakingReconnect();
    }
  }

  bool _shouldReconnectStartMatchmaking([Object? error]) {
    if (_isDisposed ||
        state.phase != MatchmakingPhase.searching ||
        state.isCancelling ||
        _resolvedPartyId != null) {
      return false;
    }

    return switch (error) {
      null => true,
      final NetworkException networkException =>
        !networkException.isTimeoutNetworkError,
      _ => false,
    };
  }

  void _scheduleStartMatchmakingReconnect() {
    if (_startMatchmakingReconnectTimer?.isActive ?? false) {
      return;
    }

    _setState(
      state.copyWith(
        phase: MatchmakingPhase.searching,
        isCancelling: false,
        error: null,
      ),
    );
    _startMatchmakingReconnectTimer = Timer(
      _startMatchmakingReconnectDelay,
      () {
        if (_shouldReconnectStartMatchmaking()) {
          unawaited(_startMatchmaking());
        }
      },
    );
  }

  void _setError(Object error) {
    _setState(
      state.copyWith(
        phase: MatchmakingPhase.error,
        isCancelling: false,
        error: error,
      ),
    );
  }

  void _setLocationRequired(Object error) {
    _setState(
      state.copyWith(
        phase: MatchmakingPhase.locationRequired,
        isCancelling: false,
        error: error,
      ),
    );
  }

  void _setLocationFailure(DeviceLocationException error) {
    _setState(
      state.copyWith(
        phase: MatchmakingPhase.locationFailure,
        isCancelling: false,
        error: error,
      ),
    );
  }

  void _setState(MatchmakingPageState nextState) {
    if (_isDisposed) {
      return;
    }

    state = nextState;
  }
}
