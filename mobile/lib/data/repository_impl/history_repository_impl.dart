import 'package:meshica_mobile_app/data/repository_impl/history_repository_mapper.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/service/history_api_service.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/repository_interface/history_repository.dart';

final class HistoryRepositoryImpl implements HistoryRepository {
  const HistoryRepositoryImpl(this._apiService);

  final HistoryApiService _apiService;

  @override
  Future<List<HistorySummary>> listHistorySummaries() async {
    try {
      final response = await _apiService.listParties(ListPartiesRequest());

      return response.parties
          .map((partySummary) => partySummary.toHistorySummary())
          .toList(growable: false);
    } on Exception catch (e, st) {
      throw mapRepositoryException(e, st);
    }
  }
}
