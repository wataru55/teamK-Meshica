import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/repository_interface/history_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/list_history_summaries_use_case.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<HistoryRepository>()])
import 'list_history_summaries_use_case_test.mocks.dart';

void main() {
  group('正常系', () {
    test('repositoryから履歴一覧を1回だけ取得する', () async {
      final repository = MockHistoryRepository();
      final expected = <HistorySummary>[
        HistorySummary(
          partyId: 'party-1',
          partyCreatedAt: DateTime(2026, 4, 23, 12),
        ),
      ];
      when(repository.listHistorySummaries()).thenAnswer((_) async => expected);
      final useCase = ListHistorySummariesUseCase(repository);

      final result = await useCase.execute();

      expect(result, expected);
      verify(repository.listHistorySummaries()).called(1);
    });
  });
}
