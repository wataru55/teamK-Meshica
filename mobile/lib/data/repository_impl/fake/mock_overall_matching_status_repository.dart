import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';

final _mockLastUpdatedAt = DateTime.utc(2026, 4, 23);

final class MockOverallMatchingStatusRepository
    implements OverallMatchingStatusRepository {
  @override
  Stream<OverallMatchingStatus> watchOverallMatchingStatus() async* {
    await Future<void>.delayed(mockRepositoryLatency);
    yield OverallMatchingStatus(
      waitingUserCount: 248,
      lastUpdatedAt: _mockLastUpdatedAt,
    );
  }
}
