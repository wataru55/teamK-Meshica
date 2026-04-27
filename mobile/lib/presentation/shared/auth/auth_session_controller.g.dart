// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_session_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// アプリ起動中に復元または確立済みのログインセッションを保持する controller です。

@ProviderFor(AuthSessionController)
final authSessionControllerProvider = AuthSessionControllerProvider._();

/// アプリ起動中に復元または確立済みのログインセッションを保持する controller です。
final class AuthSessionControllerProvider
    extends $NotifierProvider<AuthSessionController, LoginSession?> {
  /// アプリ起動中に復元または確立済みのログインセッションを保持する controller です。
  AuthSessionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authSessionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authSessionControllerHash();

  @$internal
  @override
  AuthSessionController create() => AuthSessionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LoginSession? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LoginSession?>(value),
    );
  }
}

String _$authSessionControllerHash() =>
    r'62a703ab39b9db4511f0d71c8e7c6a47f0d67119';

/// アプリ起動中に復元または確立済みのログインセッションを保持する controller です。

abstract class _$AuthSessionController extends $Notifier<LoginSession?> {
  LoginSession? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<LoginSession?, LoginSession?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LoginSession?, LoginSession?>,
              LoginSession?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
