import 'package:meshica_mobile_app/domain/model/profile.dart';

/// バディ相手の識別子と、取得済みの場合のプロフィールを表します。
class BuddyInfo {
  const BuddyInfo({
    required this.buddyId,
    required this.buddyUserId,
    this.profile,
  });

  /// バディ関係の識別子です。
  final String buddyId;

  /// バディ相手の user id です。
  final String buddyUserId;

  /// 取得済みの場合のプロフィールです。
  final Profile? profile;

  /// 取得済みプロフィールがバディ相手本人を指しているかを返します。
  bool get hasValidProfileReference =>
      profile == null || profile!.userId == buddyUserId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BuddyInfo &&
            buddyId == other.buddyId &&
            buddyUserId == other.buddyUserId &&
            profile == other.profile;
  }

  @override
  int get hashCode => Object.hash(buddyId, buddyUserId, profile);

  @override
  String toString() {
    return 'BuddyInfo('
        'buddyId: $buddyId, '
        'buddyUserId: $buddyUserId, '
        'profile: $profile'
        ')';
  }
}
