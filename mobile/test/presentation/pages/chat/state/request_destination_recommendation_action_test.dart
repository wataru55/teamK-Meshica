import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/destination_recommendation_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/request_destination_recommendation_action.dart';

void main() {
  group('RequestDestinationRecommendationAction', () {
    late FakeDestinationRecommendationRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = FakeDestinationRecommendationRepository();
      container = ProviderContainer(
        overrides: [
          destinationRecommendationRepositoryProvider.overrideWithValue(
            repository,
          ),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await repository.close();
    });

    group('正常系', () {
      test('partyIdで目的地レコメンド要求を開始し、terminal outcomeで完了する', () async {
        final subscription = container.listen(
          requestDestinationRecommendationActionProvider,
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(subscription.close);

        final runFuture = container
            .read(requestDestinationRecommendationActionProvider.notifier)
            .run(partyId: 'party-1');
        await container.pump();

        expect(
          container.read(requestDestinationRecommendationActionProvider),
          isA<AsyncLoading<void>>(),
        );
        expect(repository.callCount, 1);
        expect(repository.lastPartyId, 'party-1');

        repository.add(DestinationRecommendationOutcome.succeeded);
        await runFuture;

        expect(
          container.read(requestDestinationRecommendationActionProvider),
          isA<AsyncData<void>>(),
        );
      });

      test('実行中にrunしても追加リクエストを発火しない', () async {
        final subscription = container.listen(
          requestDestinationRecommendationActionProvider,
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(subscription.close);

        final notifier = container.read(
          requestDestinationRecommendationActionProvider.notifier,
        );
        final firstRun = notifier.run(partyId: 'party-1');
        final secondRun = notifier.run(partyId: 'party-1');
        await container.pump();

        expect(secondRun, same(firstRun));
        expect(repository.callCount, 1);

        repository.add(DestinationRecommendationOutcome.succeeded);
        await Future.wait([firstRun, secondRun]);

        expect(
          container.read(requestDestinationRecommendationActionProvider),
          isA<AsyncData<void>>(),
        );
      });
    });

    group('異常系', () {
      test('stream失敗をAsyncErrorとして保持する', () async {
        final subscription = container.listen(
          requestDestinationRecommendationActionProvider,
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(subscription.close);

        final runFuture = container
            .read(requestDestinationRecommendationActionProvider.notifier)
            .run(partyId: 'party-1');
        await container.pump();

        repository.addError(const NetworkException(message: 'offline'));
        await runFuture;

        expect(
          container.read(requestDestinationRecommendationActionProvider),
          isA<AsyncError<void>>(),
        );
      });

      test('terminal outcomeなしで終了した場合はAsyncErrorとして保持する', () async {
        final subscription = container.listen(
          requestDestinationRecommendationActionProvider,
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(subscription.close);

        final runFuture = container
            .read(requestDestinationRecommendationActionProvider.notifier)
            .run(partyId: 'party-1');
        await container.pump();

        await repository.close();
        await runFuture;

        expect(
          container.read(requestDestinationRecommendationActionProvider),
          isA<AsyncError<void>>(),
        );
      });
    });
  });
}

final class FakeDestinationRecommendationRepository
    implements DestinationRecommendationRepository {
  final StreamController<DestinationRecommendationOutcome> _controller =
      StreamController<DestinationRecommendationOutcome>();

  int callCount = 0;
  String? lastPartyId;

  void add(DestinationRecommendationOutcome outcome) {
    _controller.add(outcome);
  }

  void addError(Object error) {
    _controller.addError(error);
  }

  Future<void> close() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }

  @override
  Stream<DestinationRecommendationOutcome> requestDestinationRecommendation({
    required String partyId,
  }) {
    callCount += 1;
    lastPartyId = partyId;
    return _controller.stream;
  }
}
