// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'developer_screen_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 開発者画面の読み込みと dummy toggle 保存を扱う controller です。

@ProviderFor(DeveloperScreenController)
final developerScreenControllerProvider = DeveloperScreenControllerProvider._();

/// 開発者画面の読み込みと dummy toggle 保存を扱う controller です。
final class DeveloperScreenControllerProvider
    extends
        $AsyncNotifierProvider<
          DeveloperScreenController,
          DeveloperScreenPageState
        > {
  /// 開発者画面の読み込みと dummy toggle 保存を扱う controller です。
  DeveloperScreenControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'developerScreenControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$developerScreenControllerHash();

  @$internal
  @override
  DeveloperScreenController create() => DeveloperScreenController();
}

String _$developerScreenControllerHash() =>
    r'2a6ac9e21abc7a889d577cbf4a9d21b1455a63a9';

/// 開発者画面の読み込みと dummy toggle 保存を扱う controller です。

abstract class _$DeveloperScreenController
    extends $AsyncNotifier<DeveloperScreenPageState> {
  FutureOr<DeveloperScreenPageState> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<DeveloperScreenPageState>,
              DeveloperScreenPageState
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<DeveloperScreenPageState>,
                DeveloperScreenPageState
              >,
              AsyncValue<DeveloperScreenPageState>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
