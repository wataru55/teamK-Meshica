// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_page_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `ProfilePage` のロード状態と再取得を扱う controller です。

@ProviderFor(ProfilePageController)
final profilePageControllerProvider = ProfilePageControllerFamily._();

/// `ProfilePage` のロード状態と再取得を扱う controller です。
final class ProfilePageControllerProvider
    extends $AsyncNotifierProvider<ProfilePageController, Profile> {
  /// `ProfilePage` のロード状態と再取得を扱う controller です。
  ProfilePageControllerProvider._({
    required ProfilePageControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'profilePageControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$profilePageControllerHash();

  @override
  String toString() {
    return r'profilePageControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProfilePageController create() => ProfilePageController();

  @override
  bool operator ==(Object other) {
    return other is ProfilePageControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$profilePageControllerHash() =>
    r'6a97b9dce4473e7ffdca79f538d800951dd2f2a6';

/// `ProfilePage` のロード状態と再取得を扱う controller です。

final class ProfilePageControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ProfilePageController,
          AsyncValue<Profile>,
          Profile,
          FutureOr<Profile>,
          String
        > {
  ProfilePageControllerFamily._()
    : super(
        retry: null,
        name: r'profilePageControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `ProfilePage` のロード状態と再取得を扱う controller です。

  ProfilePageControllerProvider call({required String userId}) =>
      ProfilePageControllerProvider._(argument: userId, from: this);

  @override
  String toString() => r'profilePageControllerProvider';
}

/// `ProfilePage` のロード状態と再取得を扱う controller です。

abstract class _$ProfilePageController extends $AsyncNotifier<Profile> {
  late final _$args = ref.$arg as String;
  String get userId => _$args;

  FutureOr<Profile> build({required String userId});
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Profile>, Profile>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Profile>, Profile>,
              AsyncValue<Profile>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(userId: _$args));
  }
}
