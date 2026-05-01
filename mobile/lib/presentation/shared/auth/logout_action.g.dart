// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logout_action.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 明示ログアウトの一過性アクションを扱う provider です。

@ProviderFor(LogoutAction)
final logoutActionProvider = LogoutActionProvider._();

/// 明示ログアウトの一過性アクションを扱う provider です。
final class LogoutActionProvider
    extends $NotifierProvider<LogoutAction, AsyncValue<void>> {
  /// 明示ログアウトの一過性アクションを扱う provider です。
  LogoutActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logoutActionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logoutActionHash();

  @$internal
  @override
  LogoutAction create() => LogoutAction();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$logoutActionHash() => r'814e8d908b583d162ac2285681aade99e694673c';

/// 明示ログアウトの一過性アクションを扱う provider です。

abstract class _$LogoutAction extends $Notifier<AsyncValue<void>> {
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
