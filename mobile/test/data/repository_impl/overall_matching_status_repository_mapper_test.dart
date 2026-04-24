import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/overall_matching_status_repository_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/google/protobuf/timestamp.pb.dart'
    as google_pb;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';

void main() {
  group('正常系', () {
    test('待機人数レスポンスをdomain modelへ変換できる', () {
      final countedAt = DateTime.utc(2026, 4, 23, 12, 34, 56);
      final response = matchmaking_pb.SubscribeWaitingUserCountResponse(
        waitingUserCount: 248,
        countedAt: google_pb.Timestamp.fromDateTime(countedAt),
      );

      final status = response.toOverallMatchingStatus();

      expect(
        status,
        OverallMatchingStatus(
          waitingUserCount: 248,
          lastUpdatedAt: countedAt,
        ),
      );
    });
  });

  group('異常系', () {
    test('待機人数が未設定ならValidationExceptionを投げる', () {
      final response = matchmaking_pb.SubscribeWaitingUserCountResponse();

      expect(
        response.toOverallMatchingStatus,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            'SubscribeWaitingUserCountResponse.waitingUserCount must be set',
          ),
        ),
      );
    });

    test('最終更新時刻が未設定ならValidationExceptionを投げる', () {
      final response = matchmaking_pb.SubscribeWaitingUserCountResponse(
        waitingUserCount: 248,
      );

      expect(
        response.toOverallMatchingStatus,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            'SubscribeWaitingUserCountResponse.countedAt must be set',
          ),
        ),
      );
    });
  });
}
