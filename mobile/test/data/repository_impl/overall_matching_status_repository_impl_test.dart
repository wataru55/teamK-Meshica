import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/overall_matching_status_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/google/protobuf/timestamp.pb.dart'
    as google_pb;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/service/overall_matching_status_api_service.dart';

void main() {
  group('正常系', () {
    test('watchOverallMatchingStatusでstreamの各値をdomain modelへ変換できる', () async {
      final firstCountedAt = DateTime.utc(2026, 4, 23, 12, 0, 0);
      final secondCountedAt = DateTime.utc(2026, 4, 23, 12, 5, 0);
      final apiService = FakeOverallMatchingStatusApiService(
        subscribeWaitingUserCountHandler: (request) {
          expect(
            request,
            isA<matchmaking_pb.SubscribeWaitingUserCountRequest>(),
          );

          return Stream.fromIterable([
            matchmaking_pb.SubscribeWaitingUserCountResponse(
              waitingUserCount: 248,
              countedAt: google_pb.Timestamp.fromDateTime(firstCountedAt),
            ),
            matchmaking_pb.SubscribeWaitingUserCountResponse(
              waitingUserCount: 999,
              countedAt: google_pb.Timestamp.fromDateTime(secondCountedAt),
            ),
          ]);
        },
      );
      final repository = OverallMatchingStatusRepositoryImpl(apiService);

      final statuses = await repository.watchOverallMatchingStatus().toList();

      expect(statuses, hasLength(2));
      expect(statuses[0].waitingUserCount, 248);
      expect(statuses[1].waitingUserCount, 999);
      expect(statuses[0].lastUpdatedAt, firstCountedAt);
      expect(statuses[1].lastUpdatedAt, secondCountedAt);
    });
  });

  group('異常系', () {
    test(
      'watchOverallMatchingStatusでConnectExceptionをAppExceptionへ変換する',
      () async {
        final apiService = FakeOverallMatchingStatusApiService(
          subscribeWaitingUserCountHandler: (_) {
            return Stream<
              matchmaking_pb.SubscribeWaitingUserCountResponse
            >.error(
              connect.ConnectException(
                connect.Code.unavailable,
                'network down',
              ),
            );
          },
        );
        final repository = OverallMatchingStatusRepositoryImpl(apiService);

        await expectLater(
          repository.watchOverallMatchingStatus(),
          emitsError(
            isA<NetworkException>().having(
              (e) => e.message,
              'message',
              'network down',
            ),
          ),
        );
      },
    );

    test(
      'watchOverallMatchingStatusで待機人数未設定をValidationExceptionへ変換する',
      () async {
        final apiService = FakeOverallMatchingStatusApiService(
          subscribeWaitingUserCountHandler: (_) {
            return Stream.fromIterable([
              matchmaking_pb.SubscribeWaitingUserCountResponse(),
            ]);
          },
        );
        final repository = OverallMatchingStatusRepositoryImpl(apiService);

        await expectLater(
          repository.watchOverallMatchingStatus(),
          emitsError(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              'SubscribeWaitingUserCountResponse.waitingUserCount must be set',
            ),
          ),
        );
      },
    );

    test(
      'watchOverallMatchingStatusで最終更新時刻未設定をValidationExceptionへ変換する',
      () async {
        final apiService = FakeOverallMatchingStatusApiService(
          subscribeWaitingUserCountHandler: (_) {
            return Stream.fromIterable([
              matchmaking_pb.SubscribeWaitingUserCountResponse(
                waitingUserCount: 248,
              ),
            ]);
          },
        );
        final repository = OverallMatchingStatusRepositoryImpl(apiService);

        await expectLater(
          repository.watchOverallMatchingStatus(),
          emitsError(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              'SubscribeWaitingUserCountResponse.countedAt must be set',
            ),
          ),
        );
      },
    );
  });
}

final class FakeOverallMatchingStatusApiService
    implements OverallMatchingStatusApiService {
  FakeOverallMatchingStatusApiService({this.subscribeWaitingUserCountHandler});

  final Stream<matchmaking_pb.SubscribeWaitingUserCountResponse> Function(
    matchmaking_pb.SubscribeWaitingUserCountRequest request,
  )?
  subscribeWaitingUserCountHandler;

  matchmaking_pb.SubscribeWaitingUserCountRequest? lastRequest;

  @override
  Stream<matchmaking_pb.SubscribeWaitingUserCountResponse>
  subscribeWaitingUserCount(
    matchmaking_pb.SubscribeWaitingUserCountRequest request,
  ) {
    lastRequest = request;

    final handler = subscribeWaitingUserCountHandler;
    if (handler == null) {
      throw UnimplementedError('subscribeWaitingUserCountHandler is not set');
    }

    return handler(request);
  }
}
