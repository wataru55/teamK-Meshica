// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_edit_page_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `ProfileEditPage` の初期ロードと保存処理を扱う controller です。

@ProviderFor(ProfileEditPageController)
final profileEditPageControllerProvider = ProfileEditPageControllerFamily._();

/// `ProfileEditPage` の初期ロードと保存処理を扱う controller です。
final class ProfileEditPageControllerProvider
    extends
        $AsyncNotifierProvider<
          ProfileEditPageController,
          ProfileEditPageState
        > {
  /// `ProfileEditPage` の初期ロードと保存処理を扱う controller です。
  ProfileEditPageControllerProvider._({
    required ProfileEditPageControllerFamily super.from,
    required Profile super.argument,
  }) : super(
         retry: null,
         name: r'profileEditPageControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$profileEditPageControllerHash();

  @override
  String toString() {
    return r'profileEditPageControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProfileEditPageController create() => ProfileEditPageController();

  @override
  bool operator ==(Object other) {
    return other is ProfileEditPageControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$profileEditPageControllerHash() =>
    r'1dcd674481c029d1d6f20ab1c82b9d2748183dcc';

/// `ProfileEditPage` の初期ロードと保存処理を扱う controller です。

final class ProfileEditPageControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ProfileEditPageController,
          AsyncValue<ProfileEditPageState>,
          ProfileEditPageState,
          FutureOr<ProfileEditPageState>,
          Profile
        > {
  ProfileEditPageControllerFamily._()
    : super(
        retry: null,
        name: r'profileEditPageControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `ProfileEditPage` の初期ロードと保存処理を扱う controller です。

  ProfileEditPageControllerProvider call({required Profile initialProfile}) =>
      ProfileEditPageControllerProvider._(argument: initialProfile, from: this);

  @override
  String toString() => r'profileEditPageControllerProvider';
}

/// `ProfileEditPage` の初期ロードと保存処理を扱う controller です。

abstract class _$ProfileEditPageController
    extends $AsyncNotifier<ProfileEditPageState> {
  late final _$args = ref.$arg as Profile;
  Profile get initialProfile => _$args;

  FutureOr<ProfileEditPageState> build({required Profile initialProfile});
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<ProfileEditPageState>, ProfileEditPageState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<ProfileEditPageState>,
                ProfileEditPageState
              >,
              AsyncValue<ProfileEditPageState>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(initialProfile: _$args));
  }
}
