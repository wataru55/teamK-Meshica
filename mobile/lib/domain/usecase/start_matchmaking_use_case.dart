import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';

/// マッチメイキング開始 stream を購読する use case です。
final class StartMatchmakingUseCase {
  const StartMatchmakingUseCase(this._repository);

  final MatchmakingSessionRepository _repository;

  /// マッチ成立時の `partyId` を返す stream を開始します。
  Stream<String> execute(DeviceLocation location) {
    return _repository.startMatchmaking(location);
  }
}
