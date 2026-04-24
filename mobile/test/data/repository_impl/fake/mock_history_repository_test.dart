import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_history_repository.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';

void main() {
  group('MockHistoryRepository', () {
    test('履歴一覧を backend 想定の並び順で返す', () async {
      final repository = MockHistoryRepository();

      final histories = await repository.listHistorySummaries();

      expect(histories, hasLength(5));
      expect(
        histories.map((history) => history.partyId).toList(),
        <String>[
          'group-lunch-001',
          'group-lunch-002',
          'group-lunch-003',
          'group-lunch-004',
          'group-lunch-005',
        ],
      );
    });

    test('任意の履歴一覧を差し込める', () async {
      final expected = <HistorySummary>[
        HistorySummary(
          partyId: 'custom-party',
          partyCreatedAt: DateTime.utc(2026, 4, 22, 3, 30),
        ),
      ];
      final repository = MockHistoryRepository(summaries: expected);

      final histories = await repository.listHistorySummaries();

      expect(histories, expected);
    });
  });
}
