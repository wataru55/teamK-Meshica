import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'matchmaking_start_action_provider.g.dart';

/// マッチング開始前に必要な位置情報 permission を確認する一過性 action provider です。
@riverpod
class EnsureMatchmakingLocationPermissionAction
    extends _$EnsureMatchmakingLocationPermissionAction {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  /// 位置情報 permission を確認し、未決定なら OS の許可 dialog を表示します。
  Future<bool> run() async {
    if (state.isLoading) {
      return false;
    }

    state = const AsyncValue.loading();
    try {
      final initialStatus = await ref
          .read(checkDeviceLocationPermissionUseCaseProvider)
          .execute();
      final resultStatus =
          initialStatus == DeviceLocationPermissionStatus.denied
          ? await ref
                .read(requestDeviceLocationPermissionUseCaseProvider)
                .execute()
          : initialStatus;

      if (!ref.mounted) {
        return false;
      }

      if (!resultStatus.canFetchCurrentLocation) {
        throw PermissionException(
          message: 'device location permission required',
          cause: resultStatus,
        );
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
