import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'buddy_card_action_providers.g.dart';

/// バディ招待コード発行の一過性 action provider です。
@riverpod
class CreateMyInviteCodeAction extends _$CreateMyInviteCodeAction {
  @override
  AsyncValue<BuddyInviteCode?> build() {
    return const AsyncValue.data(null);
  }

  /// 招待コード dialog を開ける位置情報 permission かを確認します。
  Future<bool> canFetchCurrentLocation() async {
    try {
      final status = await ref
          .read(checkDeviceLocationPermissionUseCaseProvider)
          .execute();
      return _canOpenLocationAction(status);
    } on Exception {
      return false;
    }
  }

  /// 実行直前の現在地でバディ招待コードを発行します。
  Future<BuddyInviteCode?> run() async {
    if (state.isLoading) {
      return null;
    }

    state = const AsyncValue.loading();
    try {
      final inviteCode = await ref
          .read(createMyInviteCodeWithCurrentLocationUseCaseProvider)
          .execute();
      if (!ref.mounted) {
        return null;
      }

      state = AsyncValue.data(inviteCode);
      return inviteCode;
    } on Exception catch (error, stackTrace) {
      if (!ref.mounted) {
        return null;
      }

      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }

  /// 入力変更や retry 前に、前回の失敗表示だけをクリアします。
  void clearError() {
    if (!state.hasError || state.isLoading) {
      return;
    }

    state = const AsyncValue.data(null);
  }
}

/// 招待コードによるバディ作成の一過性 action provider です。
@riverpod
class CreateBuddyByInviteCodeAction extends _$CreateBuddyByInviteCodeAction {
  @override
  AsyncValue<BuddyInfo?> build() {
    return const AsyncValue.data(null);
  }

  /// コード入力 dialog を開ける位置情報 permission かを確認します。
  Future<bool> canFetchCurrentLocation() async {
    try {
      final status = await ref
          .read(checkDeviceLocationPermissionUseCaseProvider)
          .execute();
      return _canOpenLocationAction(status);
    } on Exception {
      return false;
    }
  }

  /// 指定コードと実行直前の現在地でバディを作成します。
  Future<BuddyInfo?> run({required String code}) async {
    if (state.isLoading) {
      return null;
    }

    state = const AsyncValue.loading();
    try {
      final buddy = await ref
          .read(createBuddyByInviteCodeWithCurrentLocationUseCaseProvider)
          .execute(code: code);
      if (!ref.mounted) {
        return null;
      }

      state = AsyncValue.data(buddy);
      return buddy;
    } on Exception catch (error, stackTrace) {
      if (!ref.mounted) {
        return null;
      }

      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }

  /// 入力変更や retry 前に、前回の失敗表示だけをクリアします。
  void clearError() {
    if (!state.hasError || state.isLoading) {
      return;
    }

    state = const AsyncValue.data(null);
  }
}

bool _canOpenLocationAction(DeviceLocationPermissionStatus status) {
  // On iOS, first-run notDetermined is surfaced as denied by geolocator.
  // Let the repository proceed so fetchCurrentDeviceLocation can request it.
  return status == DeviceLocationPermissionStatus.denied ||
      status.canFetchCurrentLocation;
}

/// バディ解除の一過性 action provider です。
@riverpod
class DeleteMyBuddyAction extends _$DeleteMyBuddyAction {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  /// ログイン中ユーザーのバディを解除します。
  Future<bool> run() async {
    if (state.isLoading) {
      return false;
    }

    state = const AsyncValue.loading();
    try {
      await ref.read(deleteMyBuddyUseCaseProvider).execute();
      if (!ref.mounted) {
        return false;
      }

      state = const AsyncValue.data(null);
      return true;
    } on Exception catch (error, stackTrace) {
      if (!ref.mounted) {
        return false;
      }

      state = AsyncValue.error(error, stackTrace);
      return false;
    }
  }
}
