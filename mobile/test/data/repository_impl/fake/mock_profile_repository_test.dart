import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_profile_repository.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

void main() {
  group('MockProfileRepository', () {
    test('自分プロフィール取得では isLoginUser=true の固定データを返す', () async {
      final repository = MockProfileRepository();

      final profile = await repository.getUserProfile(
        userId: MockAppData.currentUserId,
      );

      expect(profile.userId, MockAppData.currentUserId);
      expect(profile.isLoginUser, isTrue);
      expect(profile.name, 'Mock Taro');
    });

    test('更新後のプロフィールは後続取得にも反映される', () async {
      final repository = MockProfileRepository();

      final updatedProfile = await repository.updateMyProfile(
        const ProfileUpdateInput(name: 'Updated Mock', bio: 'Updated bio'),
      );
      final reloadedProfile = await repository.getUserProfile(
        userId: MockAppData.currentUserId,
      );

      expect(updatedProfile.name, 'Updated Mock');
      expect(updatedProfile.bio, 'Updated bio');
      expect(reloadedProfile, updatedProfile);
    });

    test('未登録の userId でもモックプロフィールを生成して成功応答を返す', () async {
      final repository = MockProfileRepository();

      final profile = await repository.getUserProfile(userId: 'guest-42');

      expect(profile.userId, 'guest-42');
      expect(profile.isLoginUser, isFalse);
      expect(profile.name, contains('GUEST42'));
    });
  });
}
