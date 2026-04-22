import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_page_controller.g.dart';

/// `ProfilePage` のロード状態と再取得を扱う controller です。
@riverpod
class ProfilePageController extends _$ProfilePageController {
  @override
  Future<Profile> build({required String userId}) async {
    return _load();
  }

  /// 画面のプロフィールを再取得します。
  Future<void> refresh() async {
    state = const AsyncLoading<Profile>();
    state = await AsyncValue.guard(_load);
  }

  /// 編集成功後のプロフィールを前画面へ即時反映します。
  void applyUpdatedProfile(Profile profile) {
    final currentState = state.asData?.value;
    if (currentState == null) {
      return;
    }

    state = AsyncValue.data(profile);
  }

  Future<Profile> _load() async {
    return ref.watch(getUserProfileUseCaseProvider).execute(userId: userId);
  }
}
