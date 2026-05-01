import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/buddy_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/google/protobuf/timestamp.pb.dart'
    as google_pb;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/service/matchmaking_api_service.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';

void main() {
  group('正常系', () {
    test('createMyInviteCodeで現在地をrequestに詰めて招待コードを返す', () async {
      final expiresAt = DateTime.utc(2026, 4, 30, 12);
      final apiService = FakeMatchmakingApiService(
        createMyInviteCodeHandler: (request) async {
          expect(request.latitude, 35.0);
          expect(request.longitude, 139.0);

          return matchmaking_pb.CreateMyInviteCodeResponse(
            code: 'FCBB2E',
            expiresAt: google_pb.Timestamp.fromDateTime(expiresAt),
          );
        },
      );
      final repository = BuddyRepositoryImpl(apiService);

      final inviteCode = await repository.createMyInviteCode(
        location: const DeviceLocation(latitude: 35.0, longitude: 139.0),
      );

      expect(inviteCode.code, 'FCBB2E');
      expect(inviteCode.expiresAt, expiresAt);
    });

    test('createBuddyByInviteCodeでcodeと現在地をrequestに詰めてBuddyInfoを返す', () async {
      final apiService = FakeMatchmakingApiService(
        createBuddyByInviteCodeHandler: (request) async {
          expect(request.code, 'A1B2C3');
          expect(request.latitude, 35.1);
          expect(request.longitude, 139.1);

          return matchmaking_pb.CreateBuddyByInviteCodeResponse(
            buddy: matchmaking_pb.Buddy(
              buddyId: 'buddy-1',
              buddyUserId: 'user-2',
            ),
          );
        },
      );
      final repository = BuddyRepositoryImpl(apiService);

      final buddy = await repository.createBuddyByInviteCode(
        code: 'A1B2C3',
        location: const DeviceLocation(latitude: 35.1, longitude: 139.1),
      );

      expect(buddy.buddyId, 'buddy-1');
      expect(buddy.buddyUserId, 'user-2');
    });

    test('deleteMyBuddyで空requestを送る', () async {
      final apiService = FakeMatchmakingApiService(
        deleteMyBuddyHandler: (request) async {
          expect(request, isA<matchmaking_pb.DeleteMyBuddyRequest>());
          return matchmaking_pb.DeleteMyBuddyResponse();
        },
      );
      final repository = BuddyRepositoryImpl(apiService);

      await repository.deleteMyBuddy();

      expect(apiService.deleteMyBuddyCallCount, 1);
    });
  });

  group('異常系', () {
    test('ConnectExceptionをAppExceptionへ変換する', () async {
      final apiService = FakeMatchmakingApiService(
        createMyInviteCodeHandler: (_) async {
          throw connect.ConnectException(
            connect.Code.unavailable,
            'network down',
          );
        },
      );
      final repository = BuddyRepositoryImpl(apiService);

      await expectLater(
        repository.createMyInviteCode(
          location: const DeviceLocation(latitude: 35.0, longitude: 139.0),
        ),
        throwsA(
          isA<NetworkException>().having(
            (e) => e.message,
            'message',
            'network down',
          ),
        ),
      );
    });

    test('buddy未設定の作成レスポンスをValidationExceptionへ変換する', () async {
      final apiService = FakeMatchmakingApiService(
        createBuddyByInviteCodeHandler: (_) async {
          return matchmaking_pb.CreateBuddyByInviteCodeResponse();
        },
      );
      final repository = BuddyRepositoryImpl(apiService);

      await expectLater(
        repository.createBuddyByInviteCode(
          code: 'FCBB2E',
          location: const DeviceLocation(latitude: 35.0, longitude: 139.0),
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}

final class FakeMatchmakingApiService implements MatchmakingApiService {
  FakeMatchmakingApiService({
    this.createMyInviteCodeHandler,
    this.createBuddyByInviteCodeHandler,
    this.deleteMyBuddyHandler,
  });

  final Future<matchmaking_pb.CreateMyInviteCodeResponse> Function(
    matchmaking_pb.CreateMyInviteCodeRequest request,
  )?
  createMyInviteCodeHandler;

  final Future<matchmaking_pb.CreateBuddyByInviteCodeResponse> Function(
    matchmaking_pb.CreateBuddyByInviteCodeRequest request,
  )?
  createBuddyByInviteCodeHandler;

  final Future<matchmaking_pb.DeleteMyBuddyResponse> Function(
    matchmaking_pb.DeleteMyBuddyRequest request,
  )?
  deleteMyBuddyHandler;

  int deleteMyBuddyCallCount = 0;

  @override
  Future<matchmaking_pb.GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
    matchmaking_pb.GetMyMatchmakingStatusRequest request,
  ) {
    throw UnimplementedError('getMyMatchmakingStatus is not used in this test');
  }

  @override
  Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>
  subscribeMyMatchmakingStatus(
    matchmaking_pb.SubscribeMyMatchmakingStatusRequest request, {
    connect.AbortSignal? signal,
  }) {
    throw UnimplementedError(
      'subscribeMyMatchmakingStatus is not used in this test',
    );
  }

  @override
  Future<matchmaking_pb.CreateMyInviteCodeResponse> createMyInviteCode(
    matchmaking_pb.CreateMyInviteCodeRequest request,
  ) {
    final handler = createMyInviteCodeHandler;
    if (handler == null) {
      throw UnimplementedError('createMyInviteCodeHandler is not set');
    }

    return handler(request);
  }

  @override
  Future<matchmaking_pb.CreateBuddyByInviteCodeResponse>
  createBuddyByInviteCode(
    matchmaking_pb.CreateBuddyByInviteCodeRequest request,
  ) {
    final handler = createBuddyByInviteCodeHandler;
    if (handler == null) {
      throw UnimplementedError('createBuddyByInviteCodeHandler is not set');
    }

    return handler(request);
  }

  @override
  Future<matchmaking_pb.DeleteMyBuddyResponse> deleteMyBuddy(
    matchmaking_pb.DeleteMyBuddyRequest request,
  ) {
    deleteMyBuddyCallCount += 1;

    final handler = deleteMyBuddyHandler;
    if (handler == null) {
      throw UnimplementedError('deleteMyBuddyHandler is not set');
    }

    return handler(request);
  }
}
