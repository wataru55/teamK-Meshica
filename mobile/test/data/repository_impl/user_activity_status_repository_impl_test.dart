import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/user_activity_status_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/service/matchmaking_api_service.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';

void main() {
  group('正常系', () {
    test('getMyActivityStatusでレスポンスのstatusをdomain modelへ変換できる', () async {
      final apiService = FakeMatchmakingApiService(
        getMyMatchmakingStatusHandler: (request) async {
          expect(request, isA<matchmaking_pb.GetMyMatchmakingStatusRequest>());

          return matchmaking_pb.GetMyMatchmakingStatusResponse(
            status: matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_WAITING,
          );
        },
      );
      final repository = UserActivityStatusRepositoryImpl(apiService);

      final status = await repository.getMyActivityStatus();

      expect(
        status,
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.waiting),
      );
    });

    test('watchMyActivityStatusでstreamの各値をdomain modelへ変換できる', () async {
      final apiService = FakeMatchmakingApiService(
        subscribeMyMatchmakingStatusHandler: (request) {
          expect(
            request,
            isA<matchmaking_pb.SubscribeMyMatchmakingStatusRequest>(),
          );

          return Stream.fromIterable([
            matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
              status: matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE,
              buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS,
              buddy: matchmaking_pb.Buddy(
                buddyId: 'buddy-1',
                buddyUserId: 'user-2',
              ),
            ),
            matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
              status:
                  matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_WAITING,
              buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_FAILED,
            ),
          ]);
        },
      );
      final repository = UserActivityStatusRepositoryImpl(apiService);

      final statuses = await repository.watchMyActivityStatus().toList();

      expect(statuses, hasLength(2));
      expect(statuses[0].matchmakingStatus, MatchmakingStatus.none);
      expect(statuses[0].myBuddy.status, MyBuddyStatus.success);
      expect(statuses[0].myBuddy.buddy?.buddyUserId, 'user-2');
      expect(statuses[1].matchmakingStatus, MatchmakingStatus.waiting);
      expect(statuses[1].myBuddy.status, MyBuddyStatus.failed);
    });

    test(
      'buddy contract errorでもwatchMyActivityStatusは最後のvalid buddyを維持する',
      () async {
        final apiService = FakeMatchmakingApiService(
          subscribeMyMatchmakingStatusHandler: (_) {
            return Stream.fromIterable([
              matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
                status:
                    matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE,
                buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS,
                buddy: matchmaking_pb.Buddy(
                  buddyId: 'buddy-1',
                  buddyUserId: 'user-2',
                ),
              ),
              matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
                status:
                    matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_WAITING,
                buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS,
              ),
            ]);
          },
        );
        final repository = UserActivityStatusRepositoryImpl(apiService);

        final statuses = await repository.watchMyActivityStatus().toList();

        expect(statuses, hasLength(2));
        expect(statuses[1].matchmakingStatus, MatchmakingStatus.waiting);
        expect(statuses[1].myBuddy.status, MyBuddyStatus.success);
        expect(statuses[1].myBuddy.buddy?.buddyUserId, 'user-2');
      },
    );

    test('watchMyActivityStatusとwatchMyBuddyは同じupstreamを共有する', () async {
      final apiService = FakeMatchmakingApiService(
        subscribeMyMatchmakingStatusHandler: (_) async* {
          await Future<void>.delayed(Duration.zero);
          yield matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
            status: matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE,
            buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_NONE,
          );
        },
      );
      final repository = UserActivityStatusRepositoryImpl(apiService);

      await Future.wait([
        expectLater(
          repository.watchMyActivityStatus(),
          emitsInOrder([isA<UserActivityStatus>(), emitsDone]),
        ),
        expectLater(
          repository.watchMyBuddy(),
          emitsInOrder([const MyBuddy.none(), emitsDone]),
        ),
      ]);

      expect(apiService.subscribeMyMatchmakingStatusCallCount, 1);
    });

    test('後から購読したwatchMyBuddyにも最新のbuddy状態を流す', () async {
      final keepUpstreamOpen = Completer<void>();
      void completeKeepUpstreamOpen() {
        if (!keepUpstreamOpen.isCompleted) {
          keepUpstreamOpen.complete();
        }
      }

      final apiService = FakeMatchmakingApiService(
        subscribeMyMatchmakingStatusHandler: (_) async* {
          yield matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
            status: matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE,
            buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS,
            buddy: matchmaking_pb.Buddy(
              buddyId: 'buddy-1',
              buddyUserId: 'user-2',
            ),
          );
          await keepUpstreamOpen.future;
        },
      );
      final repository = UserActivityStatusRepositoryImpl(apiService);
      final activityValues = <UserActivityStatus>[];
      final firstActivityValue = Completer<void>();
      final activitySubscription = repository.watchMyActivityStatus().listen((
        value,
      ) {
        activityValues.add(value);
        if (!firstActivityValue.isCompleted) {
          firstActivityValue.complete();
        }
      });
      addTearDown(activitySubscription.cancel);
      addTearDown(completeKeepUpstreamOpen);

      await firstActivityValue.future.timeout(
        const Duration(seconds: 1),
        onTimeout: () => fail('activity status is not emitted'),
      );

      final buddyIterator = StreamIterator(repository.watchMyBuddy());
      addTearDown(buddyIterator.cancel);
      addTearDown(completeKeepUpstreamOpen);

      expect(
        await buddyIterator.moveNext().timeout(
          const Duration(seconds: 1),
          onTimeout: () => fail('buddy status is not replayed'),
        ),
        isTrue,
      );
      expect(buddyIterator.current.status, MyBuddyStatus.success);
      expect(buddyIterator.current.buddy?.buddyUserId, 'user-2');
      expect(activityValues, hasLength(1));
      expect(apiService.subscribeMyMatchmakingStatusCallCount, 1);
    });

    test('全購読者が解除されたら共有upstreamをキャンセルする', () async {
      final upstreamCanceled = Completer<void>();
      final keepUpstreamOpen = Completer<void>();
      final apiService = FakeMatchmakingApiService(
        subscribeMyMatchmakingStatusHandler: (_) async* {
          try {
            yield matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
              status: matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE,
              buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_NONE,
            );
            await keepUpstreamOpen.future;
          } finally {
            if (!upstreamCanceled.isCompleted) {
              upstreamCanceled.complete();
            }
          }
        },
      );
      final repository = UserActivityStatusRepositoryImpl(apiService);
      final firstActivityValue = Completer<void>();
      final subscription = repository.watchMyActivityStatus().listen((_) {
        if (!firstActivityValue.isCompleted) {
          firstActivityValue.complete();
        }
      });
      addTearDown(() {
        if (!keepUpstreamOpen.isCompleted) {
          keepUpstreamOpen.complete();
        }
      });

      await firstActivityValue.future.timeout(
        const Duration(seconds: 1),
        onTimeout: () => fail('activity status is not emitted'),
      );
      await subscription.cancel();

      await upstreamCanceled.future.timeout(
        const Duration(seconds: 1),
        onTimeout: () => fail('upstream is not canceled'),
      );
      expect(apiService.subscribeMyMatchmakingStatusCallCount, 1);
    });

    test('前回stream完了後の再購読ではupstreamを張り直す', () async {
      final apiService = FakeMatchmakingApiService(
        subscribeMyMatchmakingStatusHandler: (_) {
          return Stream.value(
            matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
              status: matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE,
              buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_NONE,
            ),
          );
        },
      );
      final repository = UserActivityStatusRepositoryImpl(apiService);

      await repository.watchMyActivityStatus().toList();
      await repository.watchMyActivityStatus().toList();

      expect(apiService.subscribeMyMatchmakingStatusCallCount, 2);
    });
  });

  group('異常系', () {
    test(
      'watchMyBuddyでbuddy contract errorをValidationExceptionとして流す',
      () async {
        final apiService = FakeMatchmakingApiService(
          subscribeMyMatchmakingStatusHandler: (_) {
            return Stream.fromIterable([
              matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
                status:
                    matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE,
                buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS,
              ),
              matchmaking_pb.SubscribeMyMatchmakingStatusResponse(
                status:
                    matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE,
                buddyStatus: matchmaking_pb.BuddyStatus.BUDDY_STATUS_FAILED,
              ),
            ]);
          },
        );
        final repository = UserActivityStatusRepositoryImpl(apiService);

        await expectLater(
          repository.watchMyBuddy(),
          emitsInOrder([
            emitsError(isA<ValidationException>()),
            const MyBuddy.failed(),
            emitsDone,
          ]),
        );
      },
    );

    test(
      'watchMyActivityStatusでstreamのConnectExceptionをAppExceptionへ変換する',
      () async {
        final apiService = FakeMatchmakingApiService(
          subscribeMyMatchmakingStatusHandler: (_) {
            return Stream<
              matchmaking_pb.SubscribeMyMatchmakingStatusResponse
            >.error(
              connect.ConnectException(
                connect.Code.unavailable,
                'network down',
              ),
            );
          },
        );
        final repository = UserActivityStatusRepositoryImpl(apiService);

        await expectLater(
          repository.watchMyActivityStatus(),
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
  });
}

final class FakeMatchmakingApiService implements MatchmakingApiService {
  FakeMatchmakingApiService({
    this.getMyMatchmakingStatusHandler,
    this.subscribeMyMatchmakingStatusHandler,
  });

  final Future<matchmaking_pb.GetMyMatchmakingStatusResponse> Function(
    matchmaking_pb.GetMyMatchmakingStatusRequest request,
  )?
  getMyMatchmakingStatusHandler;

  final Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse> Function(
    matchmaking_pb.SubscribeMyMatchmakingStatusRequest request,
  )?
  subscribeMyMatchmakingStatusHandler;

  int subscribeMyMatchmakingStatusCallCount = 0;

  @override
  Future<matchmaking_pb.GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
    matchmaking_pb.GetMyMatchmakingStatusRequest request,
  ) {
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
    subscribeMyMatchmakingStatusCallCount += 1;

    final handler = subscribeMyMatchmakingStatusHandler;
    if (handler == null) {
      throw UnimplementedError(
        'subscribeMyMatchmakingStatusHandler is not set',
      );
    }

    return handler(request);
  }

  @override
  Future<matchmaking_pb.CreateMyInviteCodeResponse> createMyInviteCode(
    matchmaking_pb.CreateMyInviteCodeRequest request,
  ) {
    throw UnimplementedError('createMyInviteCode is not used in this test');
  }

  @override
  Future<matchmaking_pb.CreateBuddyByInviteCodeResponse>
  createBuddyByInviteCode(
    matchmaking_pb.CreateBuddyByInviteCodeRequest request,
  ) {
    throw UnimplementedError(
      'createBuddyByInviteCode is not used in this test',
    );
  }

  @override
  Future<matchmaking_pb.DeleteMyBuddyResponse> deleteMyBuddy(
    matchmaking_pb.DeleteMyBuddyRequest request,
  ) {
    throw UnimplementedError('deleteMyBuddy is not used in this test');
  }
}
