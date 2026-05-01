// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_external_url_action.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// チャット本文内 URL の外部起動を扱う一過性 action provider です。

@ProviderFor(OpenExternalUrlAction)
final openExternalUrlActionProvider = OpenExternalUrlActionProvider._();

/// チャット本文内 URL の外部起動を扱う一過性 action provider です。
final class OpenExternalUrlActionProvider
    extends $AsyncNotifierProvider<OpenExternalUrlAction, void> {
  /// チャット本文内 URL の外部起動を扱う一過性 action provider です。
  OpenExternalUrlActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openExternalUrlActionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openExternalUrlActionHash();

  @$internal
  @override
  OpenExternalUrlAction create() => OpenExternalUrlAction();
}

String _$openExternalUrlActionHash() =>
    r'1ea8c848b3ab40ff1cb367773fd3a56d8f510bda';

/// チャット本文内 URL の外部起動を扱う一過性 action provider です。

abstract class _$OpenExternalUrlAction extends $AsyncNotifier<void> {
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
