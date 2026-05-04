import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/topic-recommendation.pb.dart'
    as topic_pb;
import 'package:meshica_mobile_app/data/service/topic_recommendation_api_service.dart';
import 'package:meshica_mobile_app/domain/model/topic_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/topic_recommendation_repository.dart';

/// 話題レコメンド API を domain 契約へ変換する Repository 実装です。
final class TopicRecommendationRepositoryImpl
    implements TopicRecommendationRepository {
  const TopicRecommendationRepositoryImpl(this._apiService);

  final TopicRecommendationApiService _apiService;

  @override
  Stream<TopicRecommendationOutcome> requestTopicRecommendation({
    required String partyId,
  }) {
    connect.CancelableSignal? cancelSignal;
    StreamSubscription<topic_pb.RequestTopicRecommendationResponse>?
    responseSubscription;
    late final StreamController<TopicRecommendationOutcome> controller;
    var hasTerminalStatus = false;
    var hasFinished = false;

    controller = StreamController<TopicRecommendationOutcome>(
      onListen: () {
        cancelSignal = connect.CancelableSignal();

        try {
          final responseStream = _apiService.requestTopicRecommendation(
            topic_pb.RequestTopicRecommendationRequest(partyId: partyId),
            signal: cancelSignal,
          );

          responseSubscription = responseStream.listen(
            (response) {
              try {
                final outcome = response.status.toTerminalOutcomeOrNull();
                if (outcome == null) {
                  return;
                }

                hasTerminalStatus = true;
                hasFinished = true;
                controller.add(outcome);
                unawaited(responseSubscription?.cancel());
                unawaited(controller.close());
              } on Exception catch (e, st) {
                hasFinished = true;
                controller.addError(mapRepositoryException(e, st), st);
                unawaited(responseSubscription?.cancel());
                unawaited(controller.close());
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              hasFinished = true;
              if (error is Exception) {
                controller.addError(
                  mapRepositoryException(error, stackTrace),
                  stackTrace,
                );
              } else {
                controller.addError(
                  UnknownDomainException(
                    message: error.toString(),
                    cause: error,
                    stackTrace: stackTrace,
                  ),
                  stackTrace,
                );
              }
              unawaited(controller.close());
            },
            onDone: () {
              if (!hasTerminalStatus && !hasFinished) {
                final error = UnknownDomainException(
                  message:
                      'RequestTopicRecommendation stream completed before terminal status',
                  stackTrace: StackTrace.current,
                );
                controller.addError(
                  error,
                  error.stackTrace ?? StackTrace.current,
                );
              }
              hasFinished = true;
              unawaited(controller.close());
            },
          );
        } on Exception catch (e, st) {
          hasFinished = true;
          cancelSignal?.cancel(e);
          controller.addError(mapRepositoryException(e, st), st);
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
}

extension on topic_pb.RequestTopicRecommendationStatus {
  TopicRecommendationOutcome? toTerminalOutcomeOrNull() {
    return switch (this) {
      topic_pb
          .RequestTopicRecommendationStatus
          .REQUEST_TOPIC_RECOMMENDATION_STATUS_IN_PROGRESS =>
        null,
      topic_pb
          .RequestTopicRecommendationStatus
          .REQUEST_TOPIC_RECOMMENDATION_STATUS_SUCCEEDED =>
        TopicRecommendationOutcome.succeeded,
      topic_pb
          .RequestTopicRecommendationStatus
          .REQUEST_TOPIC_RECOMMENDATION_STATUS_FAILED =>
        TopicRecommendationOutcome.failed,
      topic_pb
          .RequestTopicRecommendationStatus
          .REQUEST_TOPIC_RECOMMENDATION_STATUS_RATE_LIMITED =>
        TopicRecommendationOutcome.rateLimited,
      topic_pb
          .RequestTopicRecommendationStatus
          .REQUEST_TOPIC_RECOMMENDATION_STATUS_NO_TOPIC_FOUND =>
        TopicRecommendationOutcome.noTopicFound,
      topic_pb
          .RequestTopicRecommendationStatus
          .REQUEST_TOPIC_RECOMMENDATION_STATUS_UNSPECIFIED =>
        throw UnknownDomainException(
          message: 'RequestTopicRecommendationResponse.status is unspecified',
          cause: this,
          stackTrace: StackTrace.current,
        ),
      _ => throw UnknownDomainException(
        message: 'RequestTopicRecommendationResponse.status is unknown',
        cause: this,
        stackTrace: StackTrace.current,
      ),
    };
  }
}
