// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_page_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `ChatPage` の初期取得、購読、送信、追加取得を扱う controller です。

@ProviderFor(ChatPageController)
final chatPageControllerProvider = ChatPageControllerFamily._();

/// `ChatPage` の初期取得、購読、送信、追加取得を扱う controller です。
final class ChatPageControllerProvider
    extends $AsyncNotifierProvider<ChatPageController, ChatPageState> {
  /// `ChatPage` の初期取得、購読、送信、追加取得を扱う controller です。
  ChatPageControllerProvider._({
    required ChatPageControllerFamily super.from,
    required ({String partyId, String currentUserId}) super.argument,
  }) : super(
         retry: _disableAutoRetry,
         name: r'chatPageControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatPageControllerHash();

  @override
  String toString() {
    return r'chatPageControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  ChatPageController create() => ChatPageController();

  @override
  bool operator ==(Object other) {
    return other is ChatPageControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatPageControllerHash() =>
    r'8a6a3838b8bbb25b250f15917d115923f9c07985';

/// `ChatPage` の初期取得、購読、送信、追加取得を扱う controller です。

final class ChatPageControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ChatPageController,
          AsyncValue<ChatPageState>,
          ChatPageState,
          FutureOr<ChatPageState>,
          ({String partyId, String currentUserId})
        > {
  ChatPageControllerFamily._()
    : super(
        retry: _disableAutoRetry,
        name: r'chatPageControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `ChatPage` の初期取得、購読、送信、追加取得を扱う controller です。

  ChatPageControllerProvider call({
    required String partyId,
    required String currentUserId,
  }) => ChatPageControllerProvider._(
    argument: (partyId: partyId, currentUserId: currentUserId),
    from: this,
  );

  @override
  String toString() => r'chatPageControllerProvider';
}

/// `ChatPage` の初期取得、購読、送信、追加取得を扱う controller です。

abstract class _$ChatPageController extends $AsyncNotifier<ChatPageState> {
  late final _$args = ref.$arg as ({String partyId, String currentUserId});
  String get partyId => _$args.partyId;
  String get currentUserId => _$args.currentUserId;

  FutureOr<ChatPageState> build({
    required String partyId,
    required String currentUserId,
  });
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ChatPageState>, ChatPageState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ChatPageState>, ChatPageState>,
              AsyncValue<ChatPageState>,
              Object?,
              Object?
            >;
    element.handleCreate(
      ref,
      () => build(partyId: _$args.partyId, currentUserId: _$args.currentUserId),
    );
  }
}
