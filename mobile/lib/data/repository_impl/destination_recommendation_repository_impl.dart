import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/destination-recommendation.pb.dart'
    as destination_pb;
import 'package:meshica_mobile_app/data/service/destination_recommendation_api_service.dart';
import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/destination_recommendation_repository.dart';

/// 目的地レコメンド API を domain 契約へ変換する Repository 実装です。
final class DestinationRecommendationRepositoryImpl
    implements DestinationRecommendationRepository {
  const DestinationRecommendationRepositoryImpl(this._apiService);

  final DestinationRecommendationApiService _apiService;

  @override
  Stream<DestinationRecommendationOutcome> requestDestinationRecommendation({
    required String partyId,
  }) {
    connect.CancelableSignal? cancelSignal;
    StreamSubscription<destination_pb.RequestDestinationRecommendationResponse>?
    responseSubscription;
    late final StreamController<DestinationRecommendationOutcome> controller;
    var hasTerminalStatus = false;
    var hasFinished = false;

    controller = StreamController<DestinationRecommendationOutcome>(
      onListen: () {
        cancelSignal = connect.CancelableSignal();

        try {
          final responseStream = _apiService.requestDestinationRecommendation(
            destination_pb.RequestDestinationRecommendationRequest(
              partyId: partyId,
            ),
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
                      'RequestDestinationRecommendation stream completed before terminal status',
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

extension on destination_pb.RequestDestinationRecommendationStatus {
  DestinationRecommendationOutcome? toTerminalOutcomeOrNull() {
    return switch (this) {
      destination_pb
          .RequestDestinationRecommendationStatus
          .REQUEST_DESTINATION_RECOMMENDATION_STATUS_IN_PROGRESS =>
        null,
      destination_pb
          .RequestDestinationRecommendationStatus
          .REQUEST_DESTINATION_RECOMMENDATION_STATUS_SUCCEEDED =>
        DestinationRecommendationOutcome.succeeded,
      destination_pb
          .RequestDestinationRecommendationStatus
          .REQUEST_DESTINATION_RECOMMENDATION_STATUS_FAILED =>
        DestinationRecommendationOutcome.failed,
      destination_pb
          .RequestDestinationRecommendationStatus
          .REQUEST_DESTINATION_RECOMMENDATION_STATUS_RATE_LIMITED =>
        DestinationRecommendationOutcome.rateLimited,
      destination_pb
          .RequestDestinationRecommendationStatus
          .REQUEST_DESTINATION_RECOMMENDATION_STATUS_NO_DESTINATION_FOUND =>
        DestinationRecommendationOutcome.noDestinationFound,
      destination_pb
          .RequestDestinationRecommendationStatus
          .REQUEST_DESTINATION_RECOMMENDATION_STATUS_UNSPECIFIED =>
        throw UnknownDomainException(
          message:
              'RequestDestinationRecommendationResponse.status is unspecified',
          cause: this,
          stackTrace: StackTrace.current,
        ),
      _ => throw UnknownDomainException(
        message: 'RequestDestinationRecommendationResponse.status is unknown',
        cause: this,
        stackTrace: StackTrace.current,
      ),
    };
  }
}
