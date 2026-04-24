import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/matchmaking_repository_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';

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

  group('異常系', () {
    test('UNSPECIFIEDはdomain modelへ変換せずUnknownDomainExceptionにする', () {
      expect(
        () => matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_UNSPECIFIED
            .toDomain(),
        throwsA(isA<UnknownDomainException>()),
      );
    });
  });
}
