// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_gate_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 保存済み session の復元・refresh・認証分岐を扱う controller です。

@ProviderFor(AuthGateController)
final authGateControllerProvider = AuthGateControllerProvider._();

/// 保存済み session の復元・refresh・認証分岐を扱う controller です。
final class AuthGateControllerProvider
    extends $AsyncNotifierProvider<AuthGateController, AuthGateState> {
  /// 保存済み session の復元・refresh・認証分岐を扱う controller です。
  AuthGateControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authGateControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authGateControllerHash();

  @$internal
  @override
  AuthGateController create() => AuthGateController();
}

String _$authGateControllerHash() =>
    r'838db45dccbdd73a7ec63e54b01f5538306a3057';

/// 保存済み session の復元・refresh・認証分岐を扱う controller です。

abstract class _$AuthGateController extends $AsyncNotifier<AuthGateState> {
  FutureOr<AuthGateState> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AuthGateState>, AuthGateState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AuthGateState>, AuthGateState>,
              AsyncValue<AuthGateState>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
