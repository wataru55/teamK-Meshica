// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_page_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `HistoryPage` のロード状態と再取得を扱う controller です。
// TODO(wataru): 新着 message event を履歴画面でも受けられるように、
// app/session scope の message events provider を購読する。
// event 受信時は HistorySummary.lastMessage を差し替えるか、
// historyPageControllerProvider を invalidate/refresh する。

@ProviderFor(HistoryPageController)
final historyPageControllerProvider = HistoryPageControllerProvider._();

/// `HistoryPage` のロード状態と再取得を扱う controller です。
// TODO(wataru): 新着 message event を履歴画面でも受けられるように、
// app/session scope の message events provider を購読する。
// event 受信時は HistorySummary.lastMessage を差し替えるか、
// historyPageControllerProvider を invalidate/refresh する。
final class HistoryPageControllerProvider
    extends
        $AsyncNotifierProvider<HistoryPageController, List<HistorySummary>> {
  /// `HistoryPage` のロード状態と再取得を扱う controller です。
  // TODO(wataru): 新着 message event を履歴画面でも受けられるように、
  // app/session scope の message events provider を購読する。
  // event 受信時は HistorySummary.lastMessage を差し替えるか、
  // historyPageControllerProvider を invalidate/refresh する。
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
    r'8d6db3d035c95b7de2ed014377ecc0f817f70c89';

/// `HistoryPage` のロード状態と再取得を扱う controller です。
// TODO(wataru): 新着 message event を履歴画面でも受けられるように、
// app/session scope の message events provider を購読する。
// event 受信時は HistorySummary.lastMessage を差し替えるか、
// historyPageControllerProvider を invalidate/refresh する。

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
