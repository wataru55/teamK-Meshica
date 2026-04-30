import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/matchmaking_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/service/matchmaking_api_service.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';

void main() {
  group('正常系', () {
    test('getMyMatchmakingStatusでレスポンスのstatusをdomain modelへ変換できる', () async {
      final apiService = FakeMatchmakingApiService(
        getMyMatchmakingStatusHandler: (request) async {
          expect(request, isA<matchmaking_pb.GetMyMatchmakingStatusRequest>());

          return matchmaking_pb.GetMyMatchmakingStatusResponse(
            status: matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_WAITING,
          );
        },
      );
      final repository = MatchmakingRepositoryImpl(apiService);

      final status = await repository.getMyMatchmakingStatus();

      expect(status, MatchmakingStatus.waiting);
    });
  });

  group('異常系', () {
    test('getMyMatchmakingStatusでConnectExceptionをAppExceptionへ変換する', () async {
      final apiService = FakeMatchmakingApiService(
        getMyMatchmakingStatusHandler: (_) async {
          throw connect.ConnectException(
            connect.Code.unavailable,
            'network down',
          );
        },
      );
      final repository = MatchmakingRepositoryImpl(apiService);

      await expectLater(
        repository.getMyMatchmakingStatus(),
        throwsA(
          isA<NetworkException>().having(
            (e) => e.message,
            'message',
            'network down',
          ),
        ),
      );
    });

    test(
      'getMyMatchmakingStatusでUNSPECIFIEDをUnknownDomainExceptionへ変換する',
      () async {
        final apiService = FakeMatchmakingApiService(
          getMyMatchmakingStatusHandler: (_) async {
            return matchmaking_pb.GetMyMatchmakingStatusResponse(
              status: matchmaking_pb
                  .MatchmakingStatus
                  .MATCHMAKING_STATUS_UNSPECIFIED,
            );
          },
        );
        final repository = MatchmakingRepositoryImpl(apiService);

        await expectLater(
          repository.getMyMatchmakingStatus(),
          throwsA(
            isA<UnknownDomainException>().having(
              (e) => e.message,
              'message',
              'Unexpected matchmaking status: MATCHMAKING_STATUS_UNSPECIFIED',
            ),
          ),
        );
      },
    );
  });
}

final class FakeMatchmakingApiService implements MatchmakingApiService {
  FakeMatchmakingApiService({this.getMyMatchmakingStatusHandler});

  final Future<matchmaking_pb.GetMyMatchmakingStatusResponse> Function(
    matchmaking_pb.GetMyMatchmakingStatusRequest request,
  )?
  getMyMatchmakingStatusHandler;

  matchmaking_pb.GetMyMatchmakingStatusRequest? lastRequest;

  @override
  Future<matchmaking_pb.GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
    matchmaking_pb.GetMyMatchmakingStatusRequest request,
  ) {
    lastRequest = request;

    final handler = getMyMatchmakingStatusHandler;
    if (handler == null) {
      throw UnimplementedError('getMyMatchmakingStatusHandler is not set');
    }

    return handler(request);
  }

  @override
  Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>
  subscribeMyMatchmakingStatus(
    matchmaking_pb.SubscribeMyMatchmakingStatusRequest request, {
    connect.AbortSignal? signal,
  }) {
    throw UnimplementedError('subscribeMyMatchmakingStatus is not set');
  }

  @override
  Future<matchmaking_pb.CreateMyInviteCodeResponse> createMyInviteCode(
    matchmaking_pb.CreateMyInviteCodeRequest request,
  ) {
    throw UnimplementedError('createMyInviteCode is not set');
  }

  @override
  Future<matchmaking_pb.CreateBuddyByInviteCodeResponse>
  createBuddyByInviteCode(
    matchmaking_pb.CreateBuddyByInviteCodeRequest request,
  ) {
    throw UnimplementedError('createBuddyByInviteCode is not set');
  }

  @override
  Future<matchmaking_pb.DeleteMyBuddyResponse> deleteMyBuddy(
    matchmaking_pb.DeleteMyBuddyRequest request,
  ) {
    throw UnimplementedError('deleteMyBuddy is not set');
  }
}
