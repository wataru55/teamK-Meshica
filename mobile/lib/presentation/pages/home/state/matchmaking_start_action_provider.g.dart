// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'matchmaking_start_action_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// マッチング開始前に必要な位置情報 permission を確認する一過性 action provider です。

@ProviderFor(EnsureMatchmakingLocationPermissionAction)
final ensureMatchmakingLocationPermissionActionProvider =
    EnsureMatchmakingLocationPermissionActionProvider._();

/// マッチング開始前に必要な位置情報 permission を確認する一過性 action provider です。
final class EnsureMatchmakingLocationPermissionActionProvider
    extends
        $NotifierProvider<
          EnsureMatchmakingLocationPermissionAction,
          AsyncValue<void>
        > {
  /// マッチング開始前に必要な位置情報 permission を確認する一過性 action provider です。
  EnsureMatchmakingLocationPermissionActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ensureMatchmakingLocationPermissionActionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$ensureMatchmakingLocationPermissionActionHash();

  @$internal
  @override
  EnsureMatchmakingLocationPermissionAction create() =>
      EnsureMatchmakingLocationPermissionAction();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$ensureMatchmakingLocationPermissionActionHash() =>
    r'2f27ea6d861e934ce4fd999f9e024e4389e24b89';

/// マッチング開始前に必要な位置情報 permission を確認する一過性 action provider です。

abstract class _$EnsureMatchmakingLocationPermissionAction
    extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
