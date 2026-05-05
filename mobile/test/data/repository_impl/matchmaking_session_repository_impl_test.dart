import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/matchmaking_session_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_session_api_service.dart';
import 'package:meshica_mobile_app/data/service/party_participants_api_service.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';

void main() {
  group('正常系', () {
    test('startMatchmakingでpartyId未設定イベントを無視して成立イベントだけ返す', () async {
      final matchmakingSessionApiService = FakeMatchmakingSessionApiService(
        startMatchmakingHandler: (request, {signal}) {
          expect(request, isA<StartMatchmakingV2Request>());
          expect(request.latitude, 35.681236);
          expect(request.longitude, 139.767125);

          return Stream<StartMatchmakingResponse>.fromIterable([
            StartMatchmakingResponse(),
            StartMatchmakingResponse(partyId: 'party-1'),
          ]);
        },
      );
      final repository = MatchmakingSessionRepositoryImpl(
        matchmakingSessionApiService,
        FakePartyParticipantsApiService(),
      );

      await expectLater(
        repository.startMatchmaking(_deviceLocation),
        emitsInOrder(<Object?>['party-1', emitsDone]),
      );
    });

    test('startMatchmakingの購読cancelでstreaming RPCをabortする', () async {
      final matchmakingController =
          StreamController<StartMatchmakingResponse>();
      addTearDown(matchmakingController.close);
      final matchmakingSessionApiService = FakeMatchmakingSessionApiService(
        startMatchmakingHandler: (_, {signal}) {
          return matchmakingController.stream;
        },
      );
      final repository = MatchmakingSessionRepositoryImpl(
        matchmakingSessionApiService,
        FakePartyParticipantsApiService(),
      );

      final subscription = repository
          .startMatchmaking(_deviceLocation)
          .listen(
            (_) {},
          );
      final signal = matchmakingSessionApiService.lastStartMatchmakingSignal;

      expect(signal, isNotNull);

      await subscription.cancel();

      await expectLater(
        signal!.future,
        completion(
          isA<connect.ConnectException>().having(
            (exception) => exception.code,
            'code',
            connect.Code.canceled,
          ),
        ),
      );
    });

    test('cancelMatchmakingでCancelMatchmakingRequestを送る', () async {
      final matchmakingSessionApiService = FakeMatchmakingSessionApiService(
        cancelMatchmakingHandler: (request) async {
          expect(request, isA<CancelMatchmakingRequest>());
          return CancelMatchmakingResponse();
        },
      );
      final repository = MatchmakingSessionRepositoryImpl(
        matchmakingSessionApiService,
        FakePartyParticipantsApiService(),
      );

      await repository.cancelMatchmaking();

      expect(
        matchmakingSessionApiService.lastCancelMatchmakingRequest,
        isA<CancelMatchmakingRequest>(),
      );
    });

    test('getMatchedPartyで参加者を返却順のままドメインモデルへ変換できる', () async {
      final partyParticipantsApiService = FakePartyParticipantsApiService(
        listPartyParticipantsHandler: (request) async {
          expect(request.partyId, 'party-7');

          return _listPartyParticipantsResponseFromProto3Json({
            'users': [
              {
                'id': 'user-1',
                'name': 'Taro',
                'avatarUrl': 'https://example.com/avatars/taro.png',
              },
              {'id': 'user-2', 'name': 'Hanako'},
            ],
          });
        },
      );
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(),
        partyParticipantsApiService,
      );

      final matchedParty = await repository.getMatchedParty(partyId: 'party-7');

      expect(
        matchedParty,
        const MatchedParty(
          partyId: 'party-7',
          participants: [
            MatchedPartyParticipant(
              userId: 'user-1',
              name: 'Taro',
              avatarImageUrl: 'https://example.com/avatars/taro.png',
            ),
            MatchedPartyParticipant(userId: 'user-2', name: 'Hanako'),
          ],
        ),
      );
    });
  });

  group('異常系', () {
    test('startMatchmakingで空文字のpartyIdイベントを無視する', () async {
      final response = StartMatchmakingResponse()..setField(1, '');
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(
          startMatchmakingHandler: (_, {signal}) {
            return Stream<StartMatchmakingResponse>.fromIterable([
              response,
              StartMatchmakingResponse(partyId: 'party-1'),
            ]);
          },
        ),
        FakePartyParticipantsApiService(),
      );

      await expectLater(
        repository.startMatchmaking(_deviceLocation),
        emitsInOrder(<Object?>['party-1', emitsDone]),
      );
    });

    test('getMatchedPartyでusersが0件ならStateError', () async {
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(),
        FakePartyParticipantsApiService(
          listPartyParticipantsHandler: (_) async {
            return ListPartyParticipantsResponse();
          },
        ),
      );

      await expectLater(
        repository.getMatchedParty(partyId: 'party-1'),
        throwsA(isA<StateError>()),
      );
    });

    test('getMatchedPartyでparticipantのid欠落ならStateError', () async {
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(),
        FakePartyParticipantsApiService(
          listPartyParticipantsHandler: (_) async {
            return _listPartyParticipantsResponseFromProto3Json({
              'users': [
                {'name': 'Taro'},
              ],
            });
          },
        ),
      );

      await expectLater(
        repository.getMatchedParty(partyId: 'party-1'),
        throwsA(isA<StateError>()),
      );
    });

    test('getMatchedPartyでparticipantのname欠落ならStateError', () async {
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(),
        FakePartyParticipantsApiService(
          listPartyParticipantsHandler: (_) async {
            return _listPartyParticipantsResponseFromProto3Json({
              'users': [
                {'id': 'user-1'},
              ],
            });
          },
        ),
      );

      await expectLater(
        repository.getMatchedParty(partyId: 'party-1'),
        throwsA(isA<StateError>()),
      );
    });

    test('startMatchmakingでConnectExceptionをAppExceptionへ変換する', () async {
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(
          startMatchmakingHandler: (_, {signal}) {
            return Stream<StartMatchmakingResponse>.error(
              connect.ConnectException(connect.Code.unavailable, 'HTTP 504'),
            );
          },
        ),
        FakePartyParticipantsApiService(),
      );

      await expectLater(
        repository.startMatchmaking(_deviceLocation).drain<void>(),
        throwsA(
          isA<NetworkException>()
              .having((exception) => exception.message, 'message', 'HTTP 504')
              .having(
                (exception) => exception.cause,
                'cause',
                isA<connect.ConnectException>(),
              ),
        ),
      );
    });

    test('startMatchmakingでstream error後に上流購読をcancelする', () async {
      final upstreamCanceled = Completer<void>();
      final matchmakingController = StreamController<StartMatchmakingResponse>(
        onCancel: () {
          if (!upstreamCanceled.isCompleted) {
            upstreamCanceled.complete();
          }
        },
      );
      addTearDown(() async {
        if (!matchmakingController.isClosed) {
          await matchmakingController.close();
        }
      });
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(
          startMatchmakingHandler: (_, {signal}) {
            return matchmakingController.stream;
          },
        ),
        FakePartyParticipantsApiService(),
      );

      final expectation = expectLater(
        repository.startMatchmaking(_deviceLocation),
        emitsInOrder(<Object?>[
          emitsError(isA<NetworkException>()),
          emitsDone,
        ]),
      );

      matchmakingController.addError(
        connect.ConnectException(connect.Code.unavailable, 'HTTP 504'),
        StackTrace.current,
      );

      await expectation;
      await expectLater(upstreamCanceled.future, completes);
    });

    test('cancelMatchmakingでConnectExceptionをAppExceptionへ変換する', () async {
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(
          cancelMatchmakingHandler: (_) async {
            throw connect.ConnectException(
              connect.Code.unavailable,
              'HTTP 504',
            );
          },
        ),
        FakePartyParticipantsApiService(),
      );

      await expectLater(
        repository.cancelMatchmaking(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('getMatchedPartyでConnectExceptionをAppExceptionへ変換する', () async {
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(),
        FakePartyParticipantsApiService(
          listPartyParticipantsHandler: (_) async {
            throw connect.ConnectException(
              connect.Code.unavailable,
              'HTTP 504',
            );
          },
        ),
      );

      await expectLater(
        repository.getMatchedParty(partyId: 'party-1'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('startMatchmakingでApiServiceの例外をそのまま伝播する', () async {
      final exception = StateError('start failed');
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(
          startMatchmakingHandler: (_, {signal}) {
            return Stream<StartMatchmakingResponse>.error(exception);
          },
        ),
        FakePartyParticipantsApiService(),
      );

      await expectLater(
        repository.startMatchmaking(_deviceLocation).drain<void>(),
        throwsA(same(exception)),
      );
    });

    test('getMatchedPartyでApiServiceの例外をそのまま伝播する', () async {
      final exception = StateError('participants failed');
      final repository = MatchmakingSessionRepositoryImpl(
        FakeMatchmakingSessionApiService(),
        FakePartyParticipantsApiService(
          listPartyParticipantsHandler: (_) async {
            throw exception;
          },
        ),
      );

      await expectLater(
        repository.getMatchedParty(partyId: 'party-1'),
        throwsA(same(exception)),
      );
    });
  });
}

ListPartyParticipantsResponse _listPartyParticipantsResponseFromProto3Json(
  Map<String, Object?> json,
) {
  final response = ListPartyParticipantsResponse();
  response.mergeFromProto3Json(json);
  return response;
}

final class FakeMatchmakingSessionApiService
    implements MatchmakingSessionApiService {
  FakeMatchmakingSessionApiService({
    this.startMatchmakingHandler,
    this.cancelMatchmakingHandler,
  });

  final Stream<StartMatchmakingResponse> Function(
    StartMatchmakingV2Request request, {
    connect.AbortSignal? signal,
  })?
  startMatchmakingHandler;
  final Future<CancelMatchmakingResponse> Function(
    CancelMatchmakingRequest request,
  )?
  cancelMatchmakingHandler;

  StartMatchmakingV2Request? lastStartMatchmakingRequest;
  connect.AbortSignal? lastStartMatchmakingSignal;
  CancelMatchmakingRequest? lastCancelMatchmakingRequest;

  @override
  Stream<StartMatchmakingResponse> startMatchmaking(
    StartMatchmakingV2Request request, {
    connect.AbortSignal? signal,
  }) {
    lastStartMatchmakingRequest = request;
    lastStartMatchmakingSignal = signal;

    final handler = startMatchmakingHandler;
    if (handler == null) {
      throw UnimplementedError('startMatchmakingHandler is not set');
    }

    return handler(request, signal: signal);
  }

  @override
  Future<CancelMatchmakingResponse> cancelMatchmaking(
    CancelMatchmakingRequest request,
  ) {
    lastCancelMatchmakingRequest = request;

    final handler = cancelMatchmakingHandler;
    if (handler == null) {
      throw UnimplementedError('cancelMatchmakingHandler is not set');
    }

    return handler(request);
  }
}

const _deviceLocation = DeviceLocation(
  latitude: 35.681236,
  longitude: 139.767125,
);

final class FakePartyParticipantsApiService
    implements PartyParticipantsApiService {
  FakePartyParticipantsApiService({this.listPartyParticipantsHandler});

  final Future<ListPartyParticipantsResponse> Function(
    ListPartyParticipantsRequest request,
  )?
  listPartyParticipantsHandler;

  ListPartyParticipantsRequest? lastListPartyParticipantsRequest;

  @override
  Future<ListPartyParticipantsResponse> listPartyParticipants(
    ListPartyParticipantsRequest request,
  ) {
    lastListPartyParticipantsRequest = request;

    final handler = listPartyParticipantsHandler;
    if (handler == null) {
      throw UnimplementedError('listPartyParticipantsHandler is not set');
    }

    return handler(request);
  }
}
