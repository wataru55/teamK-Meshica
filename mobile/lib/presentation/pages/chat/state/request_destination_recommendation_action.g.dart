// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_destination_recommendation_action.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// チャット画面のお店レコメンド要求を扱う一過性 action provider です。

@ProviderFor(RequestDestinationRecommendationAction)
final requestDestinationRecommendationActionProvider =
    RequestDestinationRecommendationActionProvider._();

/// チャット画面のお店レコメンド要求を扱う一過性 action provider です。
final class RequestDestinationRecommendationActionProvider
    extends
        $AsyncNotifierProvider<RequestDestinationRecommendationAction, void> {
  /// チャット画面のお店レコメンド要求を扱う一過性 action provider です。
  RequestDestinationRecommendationActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'requestDestinationRecommendationActionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$requestDestinationRecommendationActionHash();

  @$internal
  @override
  RequestDestinationRecommendationAction create() =>
      RequestDestinationRecommendationAction();
}

String _$requestDestinationRecommendationActionHash() =>
    r'726a9085c70b41a8c5ef786e35b650258ae4bd76';

/// チャット画面のお店レコメンド要求を扱う一過性 action provider です。

abstract class _$RequestDestinationRecommendationAction
    extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
