// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'matchmaking_page_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `MatchmakingPage` の開始・成立解決・キャンセル導線を扱う controller です。

@ProviderFor(MatchmakingPageController)
final matchmakingPageControllerProvider = MatchmakingPageControllerProvider._();

/// `MatchmakingPage` の開始・成立解決・キャンセル導線を扱う controller です。
final class MatchmakingPageControllerProvider
    extends $NotifierProvider<MatchmakingPageController, MatchmakingPageState> {
  /// `MatchmakingPage` の開始・成立解決・キャンセル導線を扱う controller です。
  MatchmakingPageControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'matchmakingPageControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$matchmakingPageControllerHash();

  @$internal
  @override
  MatchmakingPageController create() => MatchmakingPageController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MatchmakingPageState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MatchmakingPageState>(value),
    );
  }
}

String _$matchmakingPageControllerHash() =>
    r'7d8d0185e04e9dc3c01ecaa8125c5a5c31984143';

/// `MatchmakingPage` の開始・成立解決・キャンセル導線を扱う controller です。

abstract class _$MatchmakingPageController
    extends $Notifier<MatchmakingPageState> {
  MatchmakingPageState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<MatchmakingPageState, MatchmakingPageState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MatchmakingPageState, MatchmakingPageState>,
              MatchmakingPageState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
