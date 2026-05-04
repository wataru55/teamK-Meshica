import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/topic_recommendation_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/topic-recommendation.pb.dart'
    as topic_pb;
import 'package:meshica_mobile_app/data/service/topic_recommendation_api_service.dart';
import 'package:meshica_mobile_app/domain/model/topic_recommendation_outcome.dart';

void main() {
  group('正常系', () {
    test('IN_PROGRESSを待ってSUCCEEDEDをterminal outcomeとして返す', () async {
      final apiService = FakeTopicRecommendationApiService(
        handler: (request, {signal}) {
          expect(request.partyId, 'party-1');

          return Stream<
            topic_pb.RequestTopicRecommendationResponse
          >.fromIterable([
            _response(_inProgress),
            _response(_succeeded),
          ]);
        },
      );
      final repository = TopicRecommendationRepositoryImpl(apiService);

      final outcomes = await repository
          .requestTopicRecommendation(partyId: 'party-1')
          .toList();

      expect(outcomes, [TopicRecommendationOutcome.succeeded]);
      expect(apiService.callCount, 1);
    });

    test('RATE_LIMITEDをローカルエラーにせずterminal outcomeとして返す', () async {
      final apiService = FakeTopicRecommendationApiService(
        handler: (_, {signal}) {
          return Stream<topic_pb.RequestTopicRecommendationResponse>.value(
            _response(_rateLimited),
          );
        },
      );
      final repository = TopicRecommendationRepositoryImpl(apiService);

      await expectLater(
        repository.requestTopicRecommendation(partyId: 'party-1'),
        emitsInOrder([TopicRecommendationOutcome.rateLimited, emitsDone]),
      );
    });

    test('NO_TOPIC_FOUNDをローカルエラーにせずterminal outcomeとして返す', () async {
      final apiService = FakeTopicRecommendationApiService(
        handler: (_, {signal}) {
          return Stream<topic_pb.RequestTopicRecommendationResponse>.value(
            _response(_noTopicFound),
          );
        },
      );
      final repository = TopicRecommendationRepositoryImpl(apiService);

      await expectLater(
        repository.requestTopicRecommendation(partyId: 'party-1'),
        emitsInOrder([TopicRecommendationOutcome.noTopicFound, emitsDone]),
      );
    });

    test('FAILEDをローカルエラーにせずterminal outcomeとして返す', () async {
      final apiService = FakeTopicRecommendationApiService(
        handler: (_, {signal}) {
          return Stream<topic_pb.RequestTopicRecommendationResponse>.value(
            _response(_failed),
          );
        },
      );
      final repository = TopicRecommendationRepositoryImpl(apiService);

      await expectLater(
        repository.requestTopicRecommendation(partyId: 'party-1'),
        emitsInOrder([TopicRecommendationOutcome.failed, emitsDone]),
      );
    });

    test('購読cancelでstreaming RPCをabortする', () async {
      final responseController =
          StreamController<topic_pb.RequestTopicRecommendationResponse>();
      addTearDown(responseController.close);
      final apiService = FakeTopicRecommendationApiService(
        handler: (_, {signal}) => responseController.stream,
      );
      final repository = TopicRecommendationRepositoryImpl(apiService);

      final subscription = repository
          .requestTopicRecommendation(partyId: 'party-1')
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
      final apiService = FakeTopicRecommendationApiService(
        handler: (_, {signal}) {
          return Stream<topic_pb.RequestTopicRecommendationResponse>.value(
            _response(_unspecified),
          );
        },
      );
      final repository = TopicRecommendationRepositoryImpl(apiService);

      await expectLater(
        repository.requestTopicRecommendation(partyId: 'party-1'),
        emitsError(isA<UnknownDomainException>()),
      );
    });

    test(
      'terminal statusなしでstreamが閉じた場合はUnknownDomainExceptionへ変換する',
      () async {
        final apiService = FakeTopicRecommendationApiService(
          handler: (_, {signal}) {
            return Stream<topic_pb.RequestTopicRecommendationResponse>.value(
              _response(_inProgress),
            );
          },
        );
        final repository = TopicRecommendationRepositoryImpl(apiService);

        await expectLater(
          repository.requestTopicRecommendation(partyId: 'party-1'),
          emitsError(isA<UnknownDomainException>()),
        );
      },
    );

    test('streamのConnectExceptionはAppExceptionへ変換する', () async {
      final apiService = FakeTopicRecommendationApiService(
        handler: (_, {signal}) {
          return Stream<topic_pb.RequestTopicRecommendationResponse>.error(
            connect.ConnectException(
              connect.Code.unavailable,
              'topic stream down',
            ),
          );
        },
      );
      final repository = TopicRecommendationRepositoryImpl(apiService);

      await expectLater(
        repository.requestTopicRecommendation(partyId: 'party-1'),
        emitsError(
          isA<NetworkException>().having(
            (exception) => exception.message,
            'message',
            'topic stream down',
          ),
        ),
      );
    });
  });
}

const _inProgress = topic_pb
    .RequestTopicRecommendationStatus
    .REQUEST_TOPIC_RECOMMENDATION_STATUS_IN_PROGRESS;
const _succeeded = topic_pb
    .RequestTopicRecommendationStatus
    .REQUEST_TOPIC_RECOMMENDATION_STATUS_SUCCEEDED;
const _failed = topic_pb
    .RequestTopicRecommendationStatus
    .REQUEST_TOPIC_RECOMMENDATION_STATUS_FAILED;
const _rateLimited = topic_pb
    .RequestTopicRecommendationStatus
    .REQUEST_TOPIC_RECOMMENDATION_STATUS_RATE_LIMITED;
const _noTopicFound = topic_pb
    .RequestTopicRecommendationStatus
    .REQUEST_TOPIC_RECOMMENDATION_STATUS_NO_TOPIC_FOUND;
const _unspecified = topic_pb
    .RequestTopicRecommendationStatus
    .REQUEST_TOPIC_RECOMMENDATION_STATUS_UNSPECIFIED;

topic_pb.RequestTopicRecommendationResponse _response(
  topic_pb.RequestTopicRecommendationStatus status,
) {
  return topic_pb.RequestTopicRecommendationResponse(status: status);
}

final class FakeTopicRecommendationApiService
    implements TopicRecommendationApiService {
  FakeTopicRecommendationApiService({required this.handler});

  final Stream<topic_pb.RequestTopicRecommendationResponse> Function(
    topic_pb.RequestTopicRecommendationRequest request, {
    connect.AbortSignal? signal,
  })
  handler;

  int callCount = 0;
  connect.AbortSignal? lastSignal;

  @override
  Stream<topic_pb.RequestTopicRecommendationResponse>
  requestTopicRecommendation(
    topic_pb.RequestTopicRecommendationRequest request, {
    connect.AbortSignal? signal,
  }) {
    callCount += 1;
    lastSignal = signal;
    return handler(request, signal: signal);
  }
}
