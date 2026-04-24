import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';

/// ログイン中ユーザー本人の活動状態を取得する use case です。
final class FetchMyActivityStatusUseCase {
  const FetchMyActivityStatusUseCase(this._repository);

  final UserActivityStatusRepository _repository;

  /// ホーム画面に必要な本人活動状態を返します。
  Future<UserActivityStatus> execute() {
    return _repository.getMyActivityStatus();
  }
}
