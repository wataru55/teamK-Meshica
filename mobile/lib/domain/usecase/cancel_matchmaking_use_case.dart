import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';

/// マッチメイキング待機をキャンセルする use case です。
final class CancelMatchmakingUseCase {
  const CancelMatchmakingUseCase(this._repository);

  final MatchmakingSessionRepository _repository;

  /// 現在の待機をキャンセルします。
  Future<void> execute() {
    return _repository.cancelMatchmaking();
  }
}
