// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'buddy_view_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// HomePage のバディカード表示とプロフィール join を扱う controller です。

@ProviderFor(BuddyViewController)
final buddyViewControllerProvider = BuddyViewControllerFamily._();

/// HomePage のバディカード表示とプロフィール join を扱う controller です。
final class BuddyViewControllerProvider
    extends $NotifierProvider<BuddyViewController, BuddyViewState> {
  /// HomePage のバディカード表示とプロフィール join を扱う controller です。
  BuddyViewControllerProvider._({
    required BuddyViewControllerFamily super.from,
    required MyBuddy super.argument,
  }) : super(
         retry: null,
         name: r'buddyViewControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$buddyViewControllerHash();

  @override
  String toString() {
    return r'buddyViewControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  BuddyViewController create() => BuddyViewController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BuddyViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BuddyViewState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BuddyViewControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$buddyViewControllerHash() =>
    r'bef66ee5cd44c45733738924c8a2b3793d195a7e';

/// HomePage のバディカード表示とプロフィール join を扱う controller です。

final class BuddyViewControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          BuddyViewController,
          BuddyViewState,
          BuddyViewState,
          BuddyViewState,
          MyBuddy
        > {
  BuddyViewControllerFamily._()
    : super(
        retry: null,
        name: r'buddyViewControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// HomePage のバディカード表示とプロフィール join を扱う controller です。

  BuddyViewControllerProvider call({required MyBuddy initialBuddy}) =>
      BuddyViewControllerProvider._(argument: initialBuddy, from: this);

  @override
  String toString() => r'buddyViewControllerProvider';
}

/// HomePage のバディカード表示とプロフィール join を扱う controller です。

abstract class _$BuddyViewController extends $Notifier<BuddyViewState> {
  late final _$args = ref.$arg as MyBuddy;
  MyBuddy get initialBuddy => _$args;

  BuddyViewState build({required MyBuddy initialBuddy});
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<BuddyViewState, BuddyViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BuddyViewState, BuddyViewState>,
              BuddyViewState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(initialBuddy: _$args));
  }
}
