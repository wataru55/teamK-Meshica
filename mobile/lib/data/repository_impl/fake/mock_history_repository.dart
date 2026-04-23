import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/repository_interface/history_repository.dart';

const _mockLatency = Duration(milliseconds: 220);

final class MockHistoryRepository implements HistoryRepository {
  MockHistoryRepository({List<HistorySummary>? summaries})
    : _summaries = summaries ?? _buildDefaultSummaries();

  final List<HistorySummary> _summaries;

  @override
  Future<List<HistorySummary>> listHistorySummaries() async {
    await Future<void>.delayed(_mockLatency);
    return List<HistorySummary>.unmodifiable(_summaries);
  }
}

List<HistorySummary> _buildDefaultSummaries() {
  return <HistorySummary>[
    HistorySummary(
      partyId: 'mock-party-1',
      partyCreatedAt: DateTime.utc(2026, 4, 20, 3, 30),
      lastMessage: HistoryLastMessage(
        content: '来週もランチしましょう！',
        sentAt: DateTime.utc(2026, 4, 21, 2, 0),
      ),
    ),
    HistorySummary(
      partyId: 'mock-party-2',
      partyCreatedAt: DateTime.utc(2026, 4, 18, 3, 30),
      lastMessage: HistoryLastMessage(
        content: 'ありがとうございました！',
        sentAt: DateTime.utc(2026, 4, 18, 4, 15),
      ),
    ),
    HistorySummary(
      partyId: 'mock-party-3',
      partyCreatedAt: DateTime.utc(2026, 4, 17, 3, 30),
    ),
  ];
}
