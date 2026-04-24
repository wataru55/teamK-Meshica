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
  final now = DateTime.now();
  final may12HistoryYear = _resolveMostRecentPastYear(
    month: 5,
    day: 12,
    reference: now,
  );
  final may10HistoryYear = _resolveMostRecentPastYear(
    month: 5,
    day: 10,
    reference: now,
  );

  return <HistorySummary>[
    HistorySummary(
      partyId: 'group-lunch-001',
      partyCreatedAt: _buildLocalDate(
        year: _resolveMostRecentPastYear(month: 1, day: 15, reference: now),
        month: 1,
        day: 15,
      ),
      lastMessage: HistoryLastMessage(
        content: 'トラットリア・ローマ良さそう！予約できそうなら見ておきます。',
        sentAt: _buildLocalDate(
          year: now.year,
          month: now.month,
          day: now.day,
          hour: 12,
          minute: 45,
        ),
      ),
    ),
    HistorySummary(
      partyId: 'group-lunch-002',
      partyCreatedAt: _buildLocalDate(
        year: _resolveMostRecentPastYear(month: 2, day: 10, reference: now),
        month: 2,
        day: 10,
      ),
      lastMessage: HistoryLastMessage(
        content: '駅の近くの角にあるカフェで待ち合わせしましょう。',
        sentAt: _buildLocalDate(
          year: now.year,
          month: now.month,
          day: now.day - 1,
          hour: 15,
          minute: 20,
        ),
      ),
    ),
    HistorySummary(
      partyId: 'group-lunch-003',
      partyCreatedAt: _buildLocalDate(
        year: _resolveMostRecentPastYear(month: 3, day: 5, reference: now),
        month: 3,
        day: 5,
      ),
      lastMessage: HistoryLastMessage(
        content: '12:30に5名で予約完了しました。',
        sentAt: _buildLocalDate(
          year: now.year,
          month: now.month,
          day: now.day - 6,
          hour: 11,
          minute: 15,
        ),
      ),
    ),
    HistorySummary(
      partyId: 'group-lunch-004',
      partyCreatedAt: _buildLocalDate(
        year: may12HistoryYear,
        month: 4,
        day: 20,
      ),
      lastMessage: HistoryLastMessage(
        content: 'ここのクロワッサンは待つ価値ありでした。',
        sentAt: _buildLocalDate(
          year: may12HistoryYear,
          month: 5,
          day: 12,
          hour: 9,
        ),
      ),
    ),
    HistorySummary(
      partyId: 'group-lunch-005',
      partyCreatedAt: _buildLocalDate(
        year: may10HistoryYear,
        month: 5,
        day: 1,
      ),
      lastMessage: HistoryLastMessage(
        content: '今日は良い交流ができました。提案もありがとうございました。',
        sentAt: _buildLocalDate(
          year: may10HistoryYear,
          month: 5,
          day: 10,
          hour: 13,
          minute: 10,
        ),
      ),
    ),
  ];
}

DateTime _buildLocalDate({
  required int year,
  required int month,
  required int day,
  int hour = 12,
  int minute = 0,
}) {
  return DateTime(year, month, day, hour, minute).toUtc();
}

int _resolveMostRecentPastYear({
  required int month,
  required int day,
  required DateTime reference,
}) {
  final candidate = DateTime(reference.year, month, day, 23, 59);
  return candidate.isAfter(reference) ? reference.year - 1 : reference.year;
}
