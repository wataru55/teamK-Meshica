import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';

/// ログイン中ユーザー本人の活動状態を返す domain 契約です。
abstract interface class UserActivityStatusRepository {
  /// 現在の活動状態を返します。
  Future<UserActivityStatus> getMyActivityStatus();

  /// 活動状態の更新を購読します。
  Stream<UserActivityStatus> watchMyActivityStatus();

  /// バディ状態だけを購読します。
  Stream<MyBuddy> watchMyBuddy();
}
