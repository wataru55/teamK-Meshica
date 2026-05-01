import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/destination_recommendation_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/destination-recommendation.pb.dart'
    as destination_pb;
import 'package:meshica_mobile_app/data/service/destination_recommendation_api_service.dart';
import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';

void main() {
  group('正常系', () {
    test('IN_PROGRESSを待ってSUCCEEDEDをterminal outcomeとして返す', () async {
      final apiService = FakeDestinationRecommendationApiService(
        handler: (request, {signal}) {
          expect(request.partyId, 'party-1');

          return Stream<
            destination_pb.RequestDestinationRecommendationResponse
          >.fromIterable([
            _response(_inProgress),
            _response(_succeeded),
          ]);
        },
      );
      final repository = DestinationRecommendationRepositoryImpl(apiService);

      final outcomes = await repository
          .requestDestinationRecommendation(partyId: 'party-1')
          .toList();

      expect(outcomes, [DestinationRecommendationOutcome.succeeded]);
      expect(apiService.callCount, 1);
    });

    test('RATE_LIMITEDをローカルエラーにせずterminal outcomeとして返す', () async {
      final apiService = FakeDestinationRecommendationApiService(
        handler: (_, {signal}) {
          return Stream<
            destination_pb.RequestDestinationRecommendationResponse
          >.value(_response(_rateLimited));
        },
      );
      final repository = DestinationRecommendationRepositoryImpl(apiService);

      await expectLater(
        repository.requestDestinationRecommendation(partyId: 'party-1'),
        emitsInOrder([
          DestinationRecommendationOutcome.rateLimited,
          emitsDone,
        ]),
      );
    });

    test('購読cancelでstreaming RPCをabortする', () async {
      final responseController =
          StreamController<
            destination_pb.RequestDestinationRecommendationResponse
          >();
      addTearDown(responseController.close);
      final apiService = FakeDestinationRecommendationApiService(
        handler: (_, {signal}) => responseController.stream,
      );
      final repository = DestinationRecommendationRepositoryImpl(apiService);

      final subscription = repository
          .requestDestinationRecommendation(partyId: 'party-1')
          .listen((_) {});
      final signal = apiService.lastSignal;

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
  });

  group('異常系', () {
    test('UNSPECIFIEDはUnknownDomainExceptionへ変換する', () async {
      final apiService = FakeDestinationRecommendationApiService(
        handler: (_, {signal}) {
          return Stream<
            destination_pb.RequestDestinationRecommendationResponse
          >.value(_response(_unspecified));
        },
      );
      final repository = DestinationRecommendationRepositoryImpl(apiService);

      await expectLater(
        repository.requestDestinationRecommendation(partyId: 'party-1'),
        emitsError(isA<UnknownDomainException>()),
      );
    });

    test(
      'terminal statusなしでstreamが閉じた場合はUnknownDomainExceptionへ変換する',
      () async {
        final apiService = FakeDestinationRecommendationApiService(
          handler: (_, {signal}) {
            return Stream<
              destination_pb.RequestDestinationRecommendationResponse
            >.value(_response(_inProgress));
          },
        );
        final repository = DestinationRecommendationRepositoryImpl(apiService);

        await expectLater(
          repository.requestDestinationRecommendation(partyId: 'party-1'),
          emitsError(isA<UnknownDomainException>()),
        );
      },
    );

    test('streamのConnectExceptionはAppExceptionへ変換する', () async {
      final apiService = FakeDestinationRecommendationApiService(
        handler: (_, {signal}) {
          return Stream<
            destination_pb.RequestDestinationRecommendationResponse
          >.error(
            connect.ConnectException(
              connect.Code.unavailable,
              'destination stream down',
            ),
          );
        },
      );
      final repository = DestinationRecommendationRepositoryImpl(apiService);

      await expectLater(
        repository.requestDestinationRecommendation(partyId: 'party-1'),
        emitsError(
          isA<NetworkException>().having(
            (exception) => exception.message,
            'message',
            'destination stream down',
          ),
        ),
      );
    });
  });
}

const _inProgress = destination_pb
    .RequestDestinationRecommendationStatus
    .REQUEST_DESTINATION_RECOMMENDATION_STATUS_IN_PROGRESS;
const _succeeded = destination_pb
    .RequestDestinationRecommendationStatus
    .REQUEST_DESTINATION_RECOMMENDATION_STATUS_SUCCEEDED;
const _rateLimited = destination_pb
    .RequestDestinationRecommendationStatus
    .REQUEST_DESTINATION_RECOMMENDATION_STATUS_RATE_LIMITED;
const _unspecified = destination_pb
    .RequestDestinationRecommendationStatus
    .REQUEST_DESTINATION_RECOMMENDATION_STATUS_UNSPECIFIED;

destination_pb.RequestDestinationRecommendationResponse _response(
  destination_pb.RequestDestinationRecommendationStatus status,
) {
  return destination_pb.RequestDestinationRecommendationResponse(
    status: status,
  );
}

final class FakeDestinationRecommendationApiService
    implements DestinationRecommendationApiService {
  FakeDestinationRecommendationApiService({required this.handler});

  final Stream<destination_pb.RequestDestinationRecommendationResponse>
  Function(
    destination_pb.RequestDestinationRecommendationRequest request, {
    connect.AbortSignal? signal,
  })
  handler;

  int callCount = 0;
  connect.AbortSignal? lastSignal;

  @override
  Stream<destination_pb.RequestDestinationRecommendationResponse>
  requestDestinationRecommendation(
    destination_pb.RequestDestinationRecommendationRequest request, {
    connect.AbortSignal? signal,
  }) {
    callCount += 1;
    lastSignal = signal;
    return handler(request, signal: signal);
  }
}
