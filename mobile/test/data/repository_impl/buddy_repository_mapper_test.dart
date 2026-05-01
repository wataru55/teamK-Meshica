import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/buddy_repository_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/google/protobuf/timestamp.pb.dart'
    as google_pb;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;

void main() {
  group('正常系', () {
    test('CreateMyInviteCodeResponseをBuddyInviteCodeへ変換できる', () {
      final expiresAt = DateTime.utc(2026, 4, 30, 12);
      final inviteCode = matchmaking_pb.CreateMyInviteCodeResponse(
        code: 'FCBB2E',
        expiresAt: google_pb.Timestamp.fromDateTime(expiresAt),
      ).toBuddyInviteCode();

      expect(inviteCode.code, 'FCBB2E');
      expect(inviteCode.expiresAt, expiresAt);
    });

    test('CreateBuddyByInviteCodeResponseをBuddyInfoへ変換できる', () {
      final buddy = matchmaking_pb.CreateBuddyByInviteCodeResponse(
        buddy: matchmaking_pb.Buddy(
          buddyId: 'buddy-1',
          buddyUserId: 'user-2',
        ),
      ).toBuddyInfo();

      expect(buddy.buddyId, 'buddy-1');
      expect(buddy.buddyUserId, 'user-2');
    });
  });

  group('異常系', () {
    test('codeが空の場合はValidationExceptionにする', () {
      expect(
        () => matchmaking_pb.CreateMyInviteCodeResponse(
          expiresAt: google_pb.Timestamp.fromDateTime(DateTime.utc(2026)),
        ).toBuddyInviteCode(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('codeが6文字の大文字hexではない場合はValidationExceptionにする', () {
      expect(
        () => matchmaking_pb.CreateMyInviteCodeResponse(
          code: 'GBC123',
          expiresAt: google_pb.Timestamp.fromDateTime(DateTime.utc(2026)),
        ).toBuddyInviteCode(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('expiresAtがない場合はValidationExceptionにする', () {
      expect(
        () => matchmaking_pb.CreateMyInviteCodeResponse(
          code: 'FCBB2E',
        ).toBuddyInviteCode(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('buddyがない場合はValidationExceptionにする', () {
      expect(
        () => matchmaking_pb.CreateBuddyByInviteCodeResponse().toBuddyInfo(),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
