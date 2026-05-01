import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/delete_my_buddy_use_case.dart';

void main() {
  group('正常系', () {
    test('RepositoryのdeleteMyBuddyを呼ぶ', () async {
      final repository = FakeBuddyRepository();
      final useCase = DeleteMyBuddyUseCase(repository);

      await useCase.execute();

      expect(repository.deleteMyBuddyCallCount, 1);
    });
  });
}

final class FakeBuddyRepository implements BuddyRepository {
  int deleteMyBuddyCallCount = 0;

  @override
  Future<BuddyInviteCode> createMyInviteCode({
    required DeviceLocation location,
  }) {
    throw UnimplementedError('createMyInviteCode is not used in this test');
  }

  @override
  Future<BuddyInfo> createBuddyByInviteCode({
    required String code,
    required DeviceLocation location,
  }) {
    throw UnimplementedError(
      'createBuddyByInviteCode is not used in this test',
    );
  }

  @override
  Future<void> deleteMyBuddy() async {
    deleteMyBuddyCallCount += 1;
  }
}
