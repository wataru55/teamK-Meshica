import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/usecase/get_user_profile_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/update_my_profile_use_case.dart';

/// プロフィール取得 use case の provider です。
final getUserProfileUseCaseProvider = Provider<GetUserProfileUseCase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);

  return GetUserProfileUseCase(repository);
});

/// プロフィール更新 use case の provider です。
final updateMyProfileUseCaseProvider = Provider<UpdateMyProfileUseCase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);

  return UpdateMyProfileUseCase(repository);
});
