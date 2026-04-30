import 'package:meshica_mobile_app/domain/model/buddy_info.dart';

/// ログイン中ユーザーのバディ状態です。
enum MyBuddyStatus {
  /// バディ未連携です。
  none,

  /// バディ取得または成立が失敗した有効な応答です。
  failed,

  /// バディ連携済みです。
  success,
}

/// バディ状態と、連携済みの場合のバディ情報を表します。
class MyBuddy {
  /// バディ未連携です。
  const MyBuddy.none() : status = MyBuddyStatus.none, buddy = null;

  /// バディ取得または成立が失敗した有効な応答です。
  const MyBuddy.failed() : status = MyBuddyStatus.failed, buddy = null;

  /// バディ連携済みです。
  const MyBuddy.success({required this.buddy})
    : status = MyBuddyStatus.success,
      assert(buddy != null);

  /// 現在のバディ状態です。
  final MyBuddyStatus status;

  /// 連携済みの場合だけ保持するバディ情報です。
  final BuddyInfo? buddy;

  /// バディ情報を保持している状態かどうかを返します。
  bool get hasBuddy => status == MyBuddyStatus.success;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MyBuddy && status == other.status && buddy == other.buddy;
  }

  @override
  int get hashCode => Object.hash(status, buddy);

  @override
  String toString() {
    return 'MyBuddy(status: $status, buddy: $buddy)';
  }
}
