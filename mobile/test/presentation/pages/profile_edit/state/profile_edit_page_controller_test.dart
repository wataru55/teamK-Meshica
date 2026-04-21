import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/state/profile_edit_page_controller.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<ProfileRepository>()])
import 'profile_edit_page_controller_test.mocks.dart';

void main() {
  group('ProfileEditPageController', () {
    test('buildで渡されたプロフィールを初期値として使う', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final provider = profileEditPageControllerProvider(
        initialProfile: _initialProfile,
      );

      final state = await container.read(provider.future);

      expect(state.profile, _initialProfile);
      expect(state.isSubmitting, isFalse);
    });

    test('saveで変更された項目だけを送って最新プロフィールを反映する', () async {
      final repository = MockProfileRepository();
      when(
        repository.updateMyProfile(
          const ProfileUpdateInput(name: 'Updated Taro', bio: 'Updated bio'),
        ),
      ).thenAnswer(
        (_) async => const Profile(
          userId: 'user-1',
          name: 'Updated Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: true,
          bio: 'Updated bio',
        ),
      );
      final container = ProviderContainer(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final provider = profileEditPageControllerProvider(
        initialProfile: _initialProfile,
      );

      await container.read(provider.future);

      final updatedProfile = await container
          .read(provider.notifier)
          .save(name: 'Updated Taro', bio: 'Updated bio');

      verify(
        repository.updateMyProfile(
          const ProfileUpdateInput(name: 'Updated Taro', bio: 'Updated bio'),
        ),
      ).called(1);
      expect(updatedProfile?.name, 'Updated Taro');
      expect(
        container.read(provider).asData?.value.profile,
        updatedProfile,
      );
    });

    test('save失敗時も入力前のプロフィールを保持しつつエラー表示を出す', () async {
      final repository = MockProfileRepository();
      when(
        repository.updateMyProfile(
          const ProfileUpdateInput(name: 'Updated Taro'),
        ),
      ).thenAnswer((_) async {
        throw const FormatException('save failed');
      });
      final container = ProviderContainer(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final provider = profileEditPageControllerProvider(
        initialProfile: _initialProfile,
      );

      await container.read(provider.future);

      final updatedProfile = await container
          .read(provider.notifier)
          .save(name: 'Updated Taro', bio: 'Hello');

      expect(updatedProfile, isNull);
      verify(
        repository.updateMyProfile(
          const ProfileUpdateInput(name: 'Updated Taro'),
        ),
      ).called(1);
      final currentState = container.read(provider);
      expect(currentState.asData?.value.profile, _initialProfile);
      expect(currentState.asData?.value.isSubmitting, isFalse);
      expect(currentState.asData?.value.submissionErrorMessage, 'save failed');
    });
  });
}

const _initialProfile = Profile(
  userId: 'user-1',
  name: 'Taro',
  organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
  isLoginUser: true,
  bio: 'Hello',
);
