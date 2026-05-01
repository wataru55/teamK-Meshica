// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_page_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `HomePage` の初期ロード、待機人数購読、再試行を扱う controller です。

@ProviderFor(HomePageController)
final homePageControllerProvider = HomePageControllerProvider._();

/// `HomePage` の初期ロード、待機人数購読、再試行を扱う controller です。
final class HomePageControllerProvider
    extends $NotifierProvider<HomePageController, AsyncValue<HomePageState>> {
  /// `HomePage` の初期ロード、待機人数購読、再試行を扱う controller です。
  HomePageControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homePageControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homePageControllerHash();

  @$internal
  @override
  HomePageController create() => HomePageController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<HomePageState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<HomePageState>>(value),
    );
  }
}

String _$homePageControllerHash() =>
    r'e1a1b922989bd382959c749cb2e7e9d7b9f19457';

/// `HomePage` の初期ロード、待機人数購読、再試行を扱う controller です。

abstract class _$HomePageController
    extends $Notifier<AsyncValue<HomePageState>> {
  AsyncValue<HomePageState> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<HomePageState>, AsyncValue<HomePageState>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<HomePageState>, AsyncValue<HomePageState>>,
              AsyncValue<HomePageState>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
