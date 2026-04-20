import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';

/// プロフィール Repository 実装を注入するための provider です。
final profileRepositoryProvider = Provider<ProfileRepository>(
  (_) => throw StateError('ProfileRepository not initialized'),
);
