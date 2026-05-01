import 'dart:async';

import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'request_destination_recommendation_action.g.dart';

/// チャット画面のお店レコメンド要求を扱う一過性 action provider です。
@riverpod
class RequestDestinationRecommendationAction
    extends _$RequestDestinationRecommendationAction {
  StreamSubscription<DestinationRecommendationOutcome>? _subscription;
  Future<void>? _operation;

  /// provider 破棄時に実行中のレコメンド結果購読を解除します。
  @override
  FutureOr<void> build() {
    ref.onDispose(() {
      final subscription = _subscription;
      if (subscription != null) {
        unawaited(subscription.cancel());
      }
    });
  }

  /// [partyId] を使って目的地レコメンド要求を開始し、実行中なら同じ処理を返します。
  Future<void> run({required String partyId}) {
    final operation = _operation;
    if (operation != null) {
      return operation;
    }

    late final Future<void> nextOperation;
    nextOperation = _performRequest(partyId: partyId).whenComplete(() {
      if (identical(_operation, nextOperation)) {
        _operation = null;
      }
    });
    _operation = nextOperation;
    return nextOperation;
  }

  /// action の loading / 完了 / 失敗状態を更新しながらレコメンド要求を実行します。
  Future<void> _performRequest({required String partyId}) async {
    state = const AsyncLoading<void>();
    final nextState = await AsyncValue.guard(() async {
      await _waitForTerminalOutcome(partyId: partyId);
    });
    if (!ref.mounted) {
      return;
    }

    state = nextState;
  }

  /// use case の結果 stream を購読し、最終的な成果または失敗まで待機します。
  Future<void> _waitForTerminalOutcome({required String partyId}) async {
    final completer = Completer<void>();
    var hasTerminalOutcome = false;
    late final StreamSubscription<DestinationRecommendationOutcome>
    subscription;

    subscription = ref
        .read(requestDestinationRecommendationUseCaseProvider)
        .execute(partyId: partyId)
        .listen(
          (_) {
            hasTerminalOutcome = true;
            if (!completer.isCompleted) {
              completer.complete();
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!completer.isCompleted) {
              completer.completeError(error, stackTrace);
            }
          },
          onDone: () {
            if (hasTerminalOutcome || completer.isCompleted) {
              return;
            }

            completer.completeError(
              const UnknownDomainException(
                message:
                    'request destination recommendation completed without terminal outcome',
              ),
              StackTrace.current,
            );
          },
        );

    _subscription = subscription;
    try {
      await completer.future;
    } finally {
      if (identical(_subscription, subscription)) {
        _subscription = null;
      }
      await subscription.cancel();
    }
  }
}
