// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_page_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `HistoryPage` のロード状態と再取得を扱う controller です。

@ProviderFor(HistoryPageController)
final historyPageControllerProvider = HistoryPageControllerProvider._();

/// `HistoryPage` のロード状態と再取得を扱う controller です。
final class HistoryPageControllerProvider
    extends
        $AsyncNotifierProvider<HistoryPageController, List<HistorySummary>> {
  /// `HistoryPage` のロード状態と再取得を扱う controller です。
  HistoryPageControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: _disableAutoRetry,
        name: r'historyPageControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyPageControllerHash();

  @$internal
  @override
  HistoryPageController create() => HistoryPageController();
}

String _$historyPageControllerHash() =>
    r'b205a65640e29868daa6ae5c51b530616940dc72';

/// `HistoryPage` のロード状態と再取得を扱う controller です。

abstract class _$HistoryPageController
    extends $AsyncNotifier<List<HistorySummary>> {
  FutureOr<List<HistorySummary>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<HistorySummary>>, List<HistorySummary>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<HistorySummary>>,
                List<HistorySummary>
              >,
              AsyncValue<List<HistorySummary>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
