import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';

final class MockBuddyRepository implements BuddyRepository {
  @override
  Future<BuddyInviteCode> createMyInviteCode({
    required DeviceLocation location,
  }) async {
    await Future<void>.delayed(mockRepositoryLatency);
    return BuddyInviteCode(
      code: '123456',
      expiresAt: DateTime.utc(2026, 4, 30, 12),
    );
  }

  @override
  Future<BuddyInfo> createBuddyByInviteCode({
    required String code,
    required DeviceLocation location,
  }) async {
    await Future<void>.delayed(mockRepositoryLatency);
    return const BuddyInfo(buddyId: 'mock-buddy-1', buddyUserId: 'mock-user-2');
  }

  @override
  Future<void> deleteMyBuddy() async {
    await Future<void>.delayed(mockRepositoryLatency);
  }
}
