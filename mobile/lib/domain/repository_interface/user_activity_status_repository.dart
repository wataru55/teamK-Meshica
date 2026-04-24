import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';

/// ログイン中ユーザー本人の活動状態を返す domain 契約です。
abstract interface class UserActivityStatusRepository {
  /// 現在の活動状態を返します。
  Future<UserActivityStatus> getMyActivityStatus();
}
