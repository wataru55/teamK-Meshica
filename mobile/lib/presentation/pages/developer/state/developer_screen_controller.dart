import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/domain/model/developer_storage_snapshot.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/developer/state/developer_screen_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/error_message/resolve_error_message.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_avatar_url_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'developer_screen_controller.g.dart';

/// 開発者画面の読み込みと dummy toggle 保存を扱う controller です。
@riverpod
class DeveloperScreenController extends _$DeveloperScreenController {
  @override
  Future<DeveloperScreenPageState> build() async {
    ref.watch(currentUserIdProvider);
    ref.watch(currentUserAvatarUrlProvider);

    if (AppConfig.isProduction) {
      return _buildPageState(
        const DeveloperStorageSnapshot(
          preferences: [],
          secureStorageGroups: [],
          dummyToggleEnabled: false,
        ),
      );
    }

    return _load();
  }

  /// 画面表示用の storage snapshot を再取得します。
  Future<void> refresh() async {
    if (AppConfig.isProduction) {
      return;
    }

    state = const AsyncLoading<DeveloperScreenPageState>();
    state = await AsyncValue.guard(_load);
  }

  /// 保存導線検証用の dummy toggle を保存します。
  Future<bool> setDummyToggleEnabled({required bool isEnabled}) async {
    if (AppConfig.isProduction) {
      return false;
    }

    final currentState = state.asData?.value;
    if (currentState == null || currentState.isSaving) {
      return false;
    }

    state = AsyncValue.data(
      currentState.copyWith(isSaving: true, saveErrorMessage: null),
    );

    try {
      final snapshot = await ref
          .read(setDeveloperDummyToggleUseCaseProvider)
          .execute(isEnabled: isEnabled);
      if (!ref.mounted) {
        return false;
      }

      state = AsyncValue.data(_buildPageState(snapshot));
      return true;
    } on Exception catch (error) {
      if (!ref.mounted) {
        return false;
      }

      state = AsyncValue.data(
        currentState.copyWith(
          isSaving: false,
          saveErrorMessage: resolveErrorMessage(error),
        ),
      );
      return false;
    }
  }

  Future<DeveloperScreenPageState> _load() async {
    final snapshot = await ref
        .watch(loadDeveloperStorageSnapshotUseCaseProvider)
        .execute();

    return _buildPageState(snapshot);
  }

  DeveloperScreenPageState _buildPageState(
    DeveloperStorageSnapshot storageSnapshot,
  ) {
    return DeveloperScreenPageState(
      appMode: AppConfig.appMode,
      apiBaseUrl: AppConfig.apiBaseUrlValue,
      authRedirectUri: AppConfig.authRedirectUriValue,
      currentUserId: ref.read(currentUserIdProvider),
      currentUserAvatarUrl: ref.read(currentUserAvatarUrlProvider),
      storageSnapshot: storageSnapshot,
    );
  }
}
