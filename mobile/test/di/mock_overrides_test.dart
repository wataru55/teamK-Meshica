import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/di/mock_overrides.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('createMockOverrides で currentUserId と repository が差し替わる', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final overrides = await createMockOverrides();
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);

    final currentUserId = container.read(currentUserIdProvider);
    final historyRepository = container.read(historyRepositoryProvider);
    final profileRepository = container.read(profileRepositoryProvider);
    final histories = await historyRepository.listHistorySummaries();
    final profile = await profileRepository.getUserProfile(
      userId: MockAppData.currentUserId,
    );

    expect(currentUserId, MockAppData.currentUserId);
    expect(histories, isNotEmpty);
    expect(profile.isLoginUser, isTrue);
  });
}
