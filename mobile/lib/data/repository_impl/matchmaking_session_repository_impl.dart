import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/repository_impl/matchmaking_session_repository_mapper.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_session_api_service.dart';
import 'package:meshica_mobile_app/data/service/party_participants_api_service.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';

/// マッチメイキング関連 API の応答を domain 契約へ変換する Repository 実装です。
final class MatchmakingSessionRepositoryImpl
    implements MatchmakingSessionRepository {
  const MatchmakingSessionRepositoryImpl(
    this._matchmakingSessionApiService,
    this._partyParticipantsApiService,
  );

  final MatchmakingSessionApiService _matchmakingSessionApiService;
  final PartyParticipantsApiService _partyParticipantsApiService;

  /// マッチメイキング開始ストリームから、成立済みの `partyId` のみを流します。
  @override
  Stream<String> startMatchmaking(DeviceLocation location) {
    connect.CancelableSignal? cancelSignal;
    StreamSubscription<StartMatchmakingResponse>? responseSubscription;
    late final StreamController<String> controller;

    controller = StreamController<String>(
      onListen: () {
        cancelSignal = connect.CancelableSignal();

        try {
          final responses = _matchmakingSessionApiService.startMatchmaking(
            StartMatchmakingV2Request(
              latitude: location.latitude,
              longitude: location.longitude,
            ),
            signal: cancelSignal,
          );

          responseSubscription = responses.listen(
            (response) {
              final partyId = response.toMatchedPartyIdOrNull();
              if (partyId == null) {
                return;
              }

              controller.add(partyId);
            },
            onError: (Object error, StackTrace stackTrace) {
              controller.addError(
                _mapRepositoryStreamError(error, stackTrace),
                stackTrace,
              );
              unawaited(controller.close());
            },
            onDone: controller.close,
            cancelOnError: true,
          );
        } on Exception catch (error, stackTrace) {
          cancelSignal?.cancel(error);
          controller.addError(
            mapRepositoryException(error, stackTrace),
            stackTrace,
          );
          unawaited(controller.close());
        }
      },
      onPause: () => responseSubscription?.pause(),
      onResume: () => responseSubscription?.resume(),
      onCancel: () async {
        cancelSignal?.cancel();
        await responseSubscription?.cancel();
      },
    );

    return controller.stream;
  }

  /// 現在進行中のマッチメイキング待機をキャンセルします。
  @override
  Future<void> cancelMatchmaking() async {
    try {
      await _matchmakingSessionApiService.cancelMatchmaking(
        CancelMatchmakingRequest(),
      );
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }

  /// 指定した [partyId] の参加者一覧を取得し、`MatchedParty` へ変換します。
  @override
  Future<MatchedParty> getMatchedParty({required String partyId}) async {
    try {
      final response = await _partyParticipantsApiService.listPartyParticipants(
        ListPartyParticipantsRequest(partyId: partyId),
      );

      return response.toMatchedParty(partyId: partyId);
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }
}

Object _mapRepositoryStreamError(Object error, StackTrace stackTrace) {
  return switch (error) {
    final Exception exception => mapRepositoryException(exception, stackTrace),
    _ => error,
  };
}
