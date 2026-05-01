import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';

/// バディ招待と解除を扱う domain 契約です。
abstract interface class BuddyRepository {
  /// ログイン中ユーザーのバディ招待コードを発行します。
  Future<BuddyInviteCode> createMyInviteCode({
    required DeviceLocation location,
  });

  /// 招待コードからバディを作成します。
  Future<BuddyInfo> createBuddyByInviteCode({
    required String code,
    required DeviceLocation location,
  });

  /// ログイン中ユーザーのバディを解除します。
  Future<void> deleteMyBuddy();
}
