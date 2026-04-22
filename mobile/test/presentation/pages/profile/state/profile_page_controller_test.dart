import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/profile/state/profile_page_controller.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<ProfileRepository>()])
import 'profile_page_controller_test.mocks.dart';

void main() {
  group('ProfilePageController', () {
    test('指定したuserIdでプロフィールを取得する', () async {
      final repository = MockProfileRepository();
      when(repository.getUserProfile(userId: 'user-1')).thenAnswer(
        (_) async => _selfProfile,
      );
      final container = ProviderContainer(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final state = await container.read(
        profilePageControllerProvider(userId: 'user-1').future,
      );

      verify(repository.getUserProfile(userId: 'user-1')).called(1);
      expect(state, _selfProfile);
    });

    test('applyUpdatedProfileで現在表示中のプロフィールを差し替えられる', () async {
      final repository = MockProfileRepository();
      when(repository.getUserProfile(userId: 'user-2')).thenAnswer(
        (_) async => _otherProfile,
      );
      final container = ProviderContainer(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container.read(
        profilePageControllerProvider(userId: 'user-2').future,
      );

      const updatedProfile = Profile(
        userId: 'user-2',
        name: 'Updated User',
        organization: OrganizationModel(id: 'org-2', name: 'Meshica Lab'),
        isLoginUser: false,
        bio: 'Updated bio',
      );
      container
          .read(profilePageControllerProvider(userId: 'user-2').notifier)
          .applyUpdatedProfile(updatedProfile);

      final currentState = container.read(
        profilePageControllerProvider(userId: 'user-2'),
      );
      expect(currentState.asData?.value, updatedProfile);
    });
  });
}

const _selfProfile = Profile(
  userId: 'user-1',
  name: 'Taro',
  organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
  isLoginUser: true,
  bio: 'Hello',
);

const _otherProfile = Profile(
  userId: 'user-2',
  name: 'Hanako',
  organization: OrganizationModel(id: 'org-2', name: 'Meshica Lab'),
  isLoginUser: false,
  bio: 'Hi',
);
