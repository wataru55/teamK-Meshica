// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_page_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ログイン画面の入力状態と Cognito Hosted UI 認証 flow を扱う controller です。

@ProviderFor(LoginPageController)
final loginPageControllerProvider = LoginPageControllerProvider._();

/// ログイン画面の入力状態と Cognito Hosted UI 認証 flow を扱う controller です。
final class LoginPageControllerProvider
    extends $NotifierProvider<LoginPageController, LoginPageState> {
  /// ログイン画面の入力状態と Cognito Hosted UI 認証 flow を扱う controller です。
  LoginPageControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loginPageControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loginPageControllerHash();

  @$internal
  @override
  LoginPageController create() => LoginPageController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LoginPageState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LoginPageState>(value),
    );
  }
}

String _$loginPageControllerHash() =>
    r'88736077c61025f11ae6efe4eec4569ef1e7a59e';

/// ログイン画面の入力状態と Cognito Hosted UI 認証 flow を扱う controller です。

abstract class _$LoginPageController extends $Notifier<LoginPageState> {
  LoginPageState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<LoginPageState, LoginPageState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LoginPageState, LoginPageState>,
              LoginPageState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
