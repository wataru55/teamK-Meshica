import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';

/// ログイン中ユーザー本人の活動状態更新を購読する use case です。
final class WatchMyActivityStatusUseCase {
  const WatchMyActivityStatusUseCase(this._repository);

  final UserActivityStatusRepository _repository;

  /// ホーム画面に必要な本人活動状態の stream を返します。
  Stream<UserActivityStatus> execute() {
    return _repository.watchMyActivityStatus();
  }
}
