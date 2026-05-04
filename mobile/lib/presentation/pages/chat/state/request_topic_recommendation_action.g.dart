// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_topic_recommendation_action.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// チャット画面の話題レコメンド要求を扱う一過性 action provider です。

@ProviderFor(RequestTopicRecommendationAction)
final requestTopicRecommendationActionProvider =
    RequestTopicRecommendationActionProvider._();

/// チャット画面の話題レコメンド要求を扱う一過性 action provider です。
final class RequestTopicRecommendationActionProvider
    extends $AsyncNotifierProvider<RequestTopicRecommendationAction, void> {
  /// チャット画面の話題レコメンド要求を扱う一過性 action provider です。
  RequestTopicRecommendationActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'requestTopicRecommendationActionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$requestTopicRecommendationActionHash();

  @$internal
  @override
  RequestTopicRecommendationAction create() =>
      RequestTopicRecommendationAction();
}

String _$requestTopicRecommendationActionHash() =>
    r'768f2ebc1f1b16529ec1f3446c7395482902d1c5';

/// チャット画面の話題レコメンド要求を扱う一過性 action provider です。

abstract class _$RequestTopicRecommendationAction extends $AsyncNotifier<void> {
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
