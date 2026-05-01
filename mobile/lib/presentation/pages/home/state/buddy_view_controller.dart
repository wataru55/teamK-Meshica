// ignore_for_file: cancel_subscriptions

import 'dart:async';

import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'buddy_view_state.dart';

part 'buddy_view_controller.g.dart';

const _buddyReconnectDelay = Duration(seconds: 1);

/// HomePage のバディカード表示とプロフィール join を扱う controller です。
@riverpod
class BuddyViewController extends _$BuddyViewController {
  StreamSubscription<MyBuddy>? _buddySubscription;
  Timer? _buddyReconnectTimer;
  String? _loadedProfileBuddyUserId;
  Profile? _loadedProfile;
  String? _failedProfileBuddyUserId;
  var _profileRequestSerial = 0;

  @override
  BuddyViewState build({required MyBuddy initialBuddy}) {
    ref.onDispose(() {
      _profileRequestSerial += 1;
      _buddyReconnectTimer?.cancel();
      final subscription = _buddySubscription;
      if (subscription != null) {
        unawaited(subscription.cancel());
      }
    });

    _subscribeToBuddyStream();
    return BuddyViewState(myBuddy: initialBuddy);
  }

  /// プロフィール再読み込み CTA から linked 相手のプロフィール取得をやり直します。
  Future<void> reloadProfile() async {
    final buddy = state.buddy;
    if (buddy == null) {
      return;
    }

    _loadedProfileBuddyUserId = null;
    _loadedProfile = null;
    _failedProfileBuddyUserId = null;
    await _loadProfile(buddy);
  }

  void _subscribeToBuddyStream() {
    _buddyReconnectTimer?.cancel();
    _buddySubscription = ref
        .read(watchMyBuddyUseCaseProvider)
        .execute()
        .listen(
          (myBuddy) => unawaited(_applyBuddy(myBuddy)),
          onError: (Object error, StackTrace stackTrace) {
            _handleContractError();
          },
          onDone: _scheduleBuddyStreamReconnect,
        );
  }

  void _scheduleBuddyStreamReconnect() {
    if (!ref.mounted) {
      return;
    }

    _buddyReconnectTimer?.cancel();
    _buddyReconnectTimer = Timer(_buddyReconnectDelay, () async {
      if (!ref.mounted) {
        return;
      }

      await _buddySubscription?.cancel();
      if (!ref.mounted) {
        return;
      }

      _buddySubscription = null;
      _subscribeToBuddyStream();
    });
  }

  Future<void> _applyBuddy(MyBuddy myBuddy) async {
    if (!ref.mounted) {
      return;
    }

    final buddy = myBuddy.buddy;
    if (myBuddy.status != MyBuddyStatus.success || buddy == null) {
      _loadedProfileBuddyUserId = null;
      _loadedProfile = null;
      _failedProfileBuddyUserId = null;
      state = BuddyViewState(myBuddy: myBuddy);
      return;
    }

    final loadedProfile = _loadedProfile;
    if (_loadedProfileBuddyUserId == buddy.buddyUserId &&
        loadedProfile != null) {
      state = BuddyViewState(
        myBuddy: _withProfile(buddy, loadedProfile),
        hasContractError: state.hasContractError,
      );
      return;
    }

    if (_failedProfileBuddyUserId == buddy.buddyUserId) {
      state = BuddyViewState(
        myBuddy: myBuddy,
        hasProfileError: true,
        hasContractError: state.hasContractError,
      );
      return;
    }

    state = BuddyViewState(
      myBuddy: myBuddy,
      isProfileLoading: true,
      hasContractError: state.hasContractError,
    );
    await _loadProfile(buddy);
  }

  Future<void> _loadProfile(BuddyInfo buddy) async {
    final requestSerial = ++_profileRequestSerial;
    final buddyUserId = buddy.buddyUserId;

    state = BuddyViewState(
      myBuddy: MyBuddy.success(buddy: buddy),
      isProfileLoading: true,
      hasContractError: state.hasContractError,
    );

    try {
      final profile = await ref
          .read(getUserProfileUseCaseProvider)
          .execute(userId: buddyUserId);
      if (profile.isLoginUser || profile.userId != buddyUserId) {
        throw const ValidationException(message: 'invalid buddy profile');
      }
      if (!ref.mounted || requestSerial != _profileRequestSerial) {
        return;
      }

      final currentBuddy = state.buddy;
      if (currentBuddy?.buddyUserId != buddyUserId) {
        return;
      }

      _loadedProfileBuddyUserId = buddyUserId;
      _loadedProfile = profile;
      _failedProfileBuddyUserId = null;
      state = BuddyViewState(
        myBuddy: _withProfile(currentBuddy!, profile),
        hasContractError: state.hasContractError,
      );
    } on Exception {
      _handleProfileFailure(buddyUserId, requestSerial);
    }
  }

  void _handleProfileFailure(String buddyUserId, int requestSerial) {
    if (!ref.mounted || requestSerial != _profileRequestSerial) {
      return;
    }

    final currentBuddy = state.buddy;
    if (currentBuddy?.buddyUserId != buddyUserId) {
      return;
    }

    _loadedProfileBuddyUserId = null;
    _loadedProfile = null;
    _failedProfileBuddyUserId = buddyUserId;
    state = BuddyViewState(
      myBuddy: MyBuddy.success(buddy: currentBuddy),
      hasProfileError: true,
      hasContractError: state.hasContractError,
    );
  }

  void _handleContractError() {
    if (!ref.mounted) {
      return;
    }

    state = state.copyWith(hasContractError: true);
  }

  MyBuddy _withProfile(BuddyInfo buddy, Profile profile) {
    return MyBuddy.success(
      buddy: BuddyInfo(
        buddyId: buddy.buddyId,
        buddyUserId: buddy.buddyUserId,
        profile: profile,
      ),
    );
  }
}
