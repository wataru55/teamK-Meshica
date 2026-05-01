import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

/// HomePage のバディカードだけで扱う view-local state です。
class BuddyViewState {
  const BuddyViewState({
    required this.myBuddy,
    this.isProfileLoading = false,
    this.hasProfileError = false,
    this.hasContractError = false,
  });

  /// 現在カード表示に使うバディ状態です。
  final MyBuddy myBuddy;

  /// linked 相手のプロフィールを取得中かどうかです。
  final bool isProfileLoading;

  /// linked 相手のプロフィール取得または検証に失敗したかどうかです。
  final bool hasProfileError;

  /// buddy stream 上の契約不整合をカード近傍で表示するかどうかです。
  final bool hasContractError;

  /// バディ未連携カードを表示するかどうかです。
  bool get isUnlinked => !isLinked;

  /// linked カードを表示するかどうかです。
  bool get isLinked => myBuddy.status == MyBuddyStatus.success && buddy != null;

  /// linked 相手のバディ情報です。
  BuddyInfo? get buddy => myBuddy.buddy;

  /// 取得済みの linked 相手プロフィールです。
  Profile? get profile => buddy?.profile;

  /// 一部 field を差し替えた state を返します。
  BuddyViewState copyWith({
    MyBuddy? myBuddy,
    bool? isProfileLoading,
    bool? hasProfileError,
    bool? hasContractError,
  }) {
    return BuddyViewState(
      myBuddy: myBuddy ?? this.myBuddy,
      isProfileLoading: isProfileLoading ?? this.isProfileLoading,
      hasProfileError: hasProfileError ?? this.hasProfileError,
      hasContractError: hasContractError ?? this.hasContractError,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BuddyViewState &&
            myBuddy == other.myBuddy &&
            isProfileLoading == other.isProfileLoading &&
            hasProfileError == other.hasProfileError &&
            hasContractError == other.hasContractError;
  }

  @override
  int get hashCode {
    return Object.hash(
      myBuddy,
      isProfileLoading,
      hasProfileError,
      hasContractError,
    );
  }

  @override
  String toString() {
    return 'BuddyViewState('
        'myBuddy: $myBuddy, '
        'isProfileLoading: $isProfileLoading, '
        'hasProfileError: $hasProfileError, '
        'hasContractError: $hasContractError'
        ')';
  }
}
