import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';

part 'user_activity_status.freezed.dart';

/// ログイン中ユーザー本人の現在の活動状態です。
@freezed
abstract class UserActivityStatus with _$UserActivityStatus {
  const UserActivityStatus._();

  /// マッチメイキング状態とバディ状態を保持します。
  const factory UserActivityStatus({
    required MatchmakingStatus matchmakingStatus,
    @Default(MyBuddy.none()) MyBuddy myBuddy,
  }) = _UserActivityStatus;
}
