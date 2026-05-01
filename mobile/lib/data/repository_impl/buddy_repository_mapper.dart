import 'package:meshica_mobile_app/data/repository_impl/matchmaking_repository_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/shared/validator/api_contract_field_validator.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';

final _sixCharacterHexCodePattern = RegExp(r'^[0-9A-F]{6}$');

extension CreateMyInviteCodeResponseMapper
    on matchmaking_pb.CreateMyInviteCodeResponse {
  /// 招待コード発行レスポンスを domain model へ変換します。
  BuddyInviteCode toBuddyInviteCode() {
    validateApiContractNonEmptyString(
      code,
      fieldPath: 'CreateMyInviteCodeResponse.code',
      cause: this,
    );
    validateApiContractField(
      _sixCharacterHexCodePattern.hasMatch(code),
      message:
          'CreateMyInviteCodeResponse.code must be 6 uppercase hex characters',
      cause: this,
    );
    validateApiContractFieldPresence(
      hasExpiresAt(),
      fieldPath: 'CreateMyInviteCodeResponse.expiresAt',
      cause: this,
    );

    return BuddyInviteCode(
      code: code,
      expiresAt: DateTime.fromMicrosecondsSinceEpoch(
        expiresAt.seconds.toInt() * Duration.microsecondsPerSecond +
            (expiresAt.nanos ~/ 1000),
        isUtc: true,
      ),
    );
  }
}

extension CreateBuddyByInviteCodeResponseMapper
    on matchmaking_pb.CreateBuddyByInviteCodeResponse {
  /// バディ作成レスポンスを domain model へ変換します。
  BuddyInfo toBuddyInfo() {
    validateApiContractFieldPresence(
      hasBuddy(),
      fieldPath: 'CreateBuddyByInviteCodeResponse.buddy',
      cause: this,
    );

    return buddy.toDomain();
  }
}
