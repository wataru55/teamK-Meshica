import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';

/// ログイン中ユーザー本人のバディ状態更新を購読する use case です。
final class WatchMyBuddyUseCase {
  const WatchMyBuddyUseCase(this._repository);

  final UserActivityStatusRepository _repository;

  /// バディカードの view-local state に必要なバディ状態 stream を返します。
  Stream<MyBuddy> execute() {
    return _repository.watchMyBuddy();
  }
}
