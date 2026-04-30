import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/matchmaking_repository_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';

void main() {
  group('正常系', () {
    test('NONEをdomainのnoneへ変換できる', () {
      final status = matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE
          .toDomain();

      expect(status, MatchmakingStatus.none);
    });

    test('WAITINGをdomainのwaitingへ変換できる', () {
      final status = matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_WAITING
          .toDomain();

      expect(status, MatchmakingStatus.waiting);
    });
  });

  group('正常系', () {
    test('BUDDY_STATUS_NONEをdomainのnoneへ変換できる', () {
      final buddy = matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
        buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_NONE,
      ).toMyBuddy();

      expect(buddy.status, MyBuddyStatus.none);
      expect(buddy.buddy, isNull);
    });

    test('BUDDY_STATUS_FAILEDをdomainのfailedへ変換できる', () {
      final buddy = matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
        buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_FAILED,
      ).toMyBuddy();

      expect(buddy.status, MyBuddyStatus.failed);
      expect(buddy.buddy, isNull);
    });

    test('BUDDY_STATUS_SUCCESSをBuddyInfoつきのsuccessへ変換できる', () {
      final buddy = matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
        buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS,
        buddy: matchmaking_pb.Buddy(
          buddyId: 'buddy-1',
          buddyUserId: 'user-2',
        ),
      ).toMyBuddy();

      expect(buddy.status, MyBuddyStatus.success);
      expect(buddy.buddy?.buddyId, 'buddy-1');
      expect(buddy.buddy?.buddyUserId, 'user-2');
    });
  });

  group('異常系', () {
    test('UNSPECIFIEDはdomain modelへ変換せずUnknownDomainExceptionにする', () {
      expect(
        () => matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_UNSPECIFIED
            .toDomain(),
        throwsA(isA<UnknownDomainException>()),
      );
    });

    test('BUDDY_STATUS_UNSPECIFIEDはValidationExceptionにする', () {
      expect(
        () => matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
          buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_UNSPECIFIED,
        ).toMyBuddy(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('successでbuddyがない場合はValidationExceptionにする', () {
      expect(
        () => matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
          buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS,
        ).toMyBuddy(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('successでbuddyIdが空の場合はValidationExceptionにする', () {
      expect(
        () => matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
          buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS,
          buddy: matchmaking_pb.Buddy(buddyUserId: 'user-2'),
        ).toMyBuddy(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('successでbuddyUserIdが空の場合はValidationExceptionにする', () {
      expect(
        () => matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
          buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS,
          buddy: matchmaking_pb.Buddy(buddyId: 'buddy-1'),
        ).toMyBuddy(),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
