import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/create_buddy_by_invite_code_use_case.dart';

void main() {
  group('正常系', () {
    test('Repositoryの戻り値をそのまま返す', () async {
      const buddy = BuddyInfo(buddyId: 'buddy-1', buddyUserId: 'user-2');
      final repository = FakeBuddyRepository(createBuddyResult: buddy);
      final useCase = CreateBuddyByInviteCodeUseCase(repository);
      const location = DeviceLocation(latitude: 35.0, longitude: 139.0);

      final result = await useCase.execute(code: 'FCBB2E', location: location);

      expect(result, buddy);
      expect(repository.createBuddyCallCount, 1);
      expect(repository.lastCode, 'FCBB2E');
      expect(repository.lastLocation, location);
    });
  });
}

final class FakeBuddyRepository implements BuddyRepository {
  FakeBuddyRepository({required this.createBuddyResult});

  final BuddyInfo createBuddyResult;
  int createBuddyCallCount = 0;
  String? lastCode;
  DeviceLocation? lastLocation;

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
  }) async {
    createBuddyCallCount += 1;
    lastCode = code;
    lastLocation = location;
    return createBuddyResult;
  }

  @override
  Future<void> deleteMyBuddy() {
    throw UnimplementedError('deleteMyBuddy is not used in this test');
  }
}
