// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'buddy_card_action_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// バディ招待コード発行の一過性 action provider です。

@ProviderFor(CreateMyInviteCodeAction)
final createMyInviteCodeActionProvider = CreateMyInviteCodeActionProvider._();

/// バディ招待コード発行の一過性 action provider です。
final class CreateMyInviteCodeActionProvider
    extends
        $NotifierProvider<
          CreateMyInviteCodeAction,
          AsyncValue<BuddyInviteCode?>
        > {
  /// バディ招待コード発行の一過性 action provider です。
  CreateMyInviteCodeActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createMyInviteCodeActionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createMyInviteCodeActionHash();

  @$internal
  @override
  CreateMyInviteCodeAction create() => CreateMyInviteCodeAction();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<BuddyInviteCode?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<BuddyInviteCode?>>(value),
    );
  }
}

String _$createMyInviteCodeActionHash() =>
    r'7278c30b01e65356dc5ab5cf77fbdb6dcdf68631';

/// バディ招待コード発行の一過性 action provider です。

abstract class _$CreateMyInviteCodeAction
    extends $Notifier<AsyncValue<BuddyInviteCode?>> {
  AsyncValue<BuddyInviteCode?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<BuddyInviteCode?>, AsyncValue<BuddyInviteCode?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<BuddyInviteCode?>,
                AsyncValue<BuddyInviteCode?>
              >,
              AsyncValue<BuddyInviteCode?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// 招待コードによるバディ作成の一過性 action provider です。

@ProviderFor(CreateBuddyByInviteCodeAction)
final createBuddyByInviteCodeActionProvider =
    CreateBuddyByInviteCodeActionProvider._();

/// 招待コードによるバディ作成の一過性 action provider です。
final class CreateBuddyByInviteCodeActionProvider
    extends
        $NotifierProvider<
          CreateBuddyByInviteCodeAction,
          AsyncValue<BuddyInfo?>
        > {
  /// 招待コードによるバディ作成の一過性 action provider です。
  CreateBuddyByInviteCodeActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createBuddyByInviteCodeActionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createBuddyByInviteCodeActionHash();

  @$internal
  @override
  CreateBuddyByInviteCodeAction create() => CreateBuddyByInviteCodeAction();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<BuddyInfo?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<BuddyInfo?>>(value),
    );
  }
}

String _$createBuddyByInviteCodeActionHash() =>
    r'fa00e45c44210bcac8c37880e11075c49f86ea54';

/// 招待コードによるバディ作成の一過性 action provider です。

abstract class _$CreateBuddyByInviteCodeAction
    extends $Notifier<AsyncValue<BuddyInfo?>> {
  AsyncValue<BuddyInfo?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<BuddyInfo?>, AsyncValue<BuddyInfo?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<BuddyInfo?>, AsyncValue<BuddyInfo?>>,
              AsyncValue<BuddyInfo?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// バディ解除の一過性 action provider です。

@ProviderFor(DeleteMyBuddyAction)
final deleteMyBuddyActionProvider = DeleteMyBuddyActionProvider._();

/// バディ解除の一過性 action provider です。
final class DeleteMyBuddyActionProvider
    extends $NotifierProvider<DeleteMyBuddyAction, AsyncValue<void>> {
  /// バディ解除の一過性 action provider です。
  DeleteMyBuddyActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteMyBuddyActionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteMyBuddyActionHash();

  @$internal
  @override
  DeleteMyBuddyAction create() => DeleteMyBuddyAction();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$deleteMyBuddyActionHash() =>
    r'1b974294d671850da8d71c72301f02308d7af1a6';

/// バディ解除の一過性 action provider です。

abstract class _$DeleteMyBuddyAction extends $Notifier<AsyncValue<void>> {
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
