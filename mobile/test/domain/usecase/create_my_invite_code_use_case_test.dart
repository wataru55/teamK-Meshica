import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/create_my_invite_code_use_case.dart';

void main() {
  group('正常系', () {
    test('Repositoryの戻り値をそのまま返す', () async {
      final expiresAt = DateTime.utc(2026, 4, 30, 12);
      final repository = FakeBuddyRepository(
        createMyInviteCodeResult: BuddyInviteCode(
          code: '123456',
          expiresAt: expiresAt,
        ),
      );
      final useCase = CreateMyInviteCodeUseCase(repository);
      const location = DeviceLocation(latitude: 35.0, longitude: 139.0);

      final result = await useCase.execute(location: location);

      expect(result, BuddyInviteCode(code: '123456', expiresAt: expiresAt));
      expect(repository.createMyInviteCodeCallCount, 1);
      expect(repository.lastLocation, location);
    });
  });
}

final class FakeBuddyRepository implements BuddyRepository {
  FakeBuddyRepository({required this.createMyInviteCodeResult});

  final BuddyInviteCode createMyInviteCodeResult;
  int createMyInviteCodeCallCount = 0;
  DeviceLocation? lastLocation;

  @override
  Future<BuddyInviteCode> createMyInviteCode({
    required DeviceLocation location,
  }) async {
    createMyInviteCodeCallCount += 1;
    lastLocation = location;
    return createMyInviteCodeResult;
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
  Future<void> deleteMyBuddy() {
    throw UnimplementedError('deleteMyBuddy is not used in this test');
  }
}
