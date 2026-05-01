// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_events_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ログイン中ユーザー向けメッセージイベントを session scope で購読する controller です。

@ProviderFor(MessageEventsController)
final messageEventsControllerProvider = MessageEventsControllerProvider._();

/// ログイン中ユーザー向けメッセージイベントを session scope で購読する controller です。
final class MessageEventsControllerProvider
    extends $NotifierProvider<MessageEventsController, MessageEventsState> {
  /// ログイン中ユーザー向けメッセージイベントを session scope で購読する controller です。
  MessageEventsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messageEventsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messageEventsControllerHash();

  @$internal
  @override
  MessageEventsController create() => MessageEventsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MessageEventsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MessageEventsState>(value),
    );
  }
}

String _$messageEventsControllerHash() =>
    r'8a83a7a0b85cbbe675d3ee7d4cbe5dd241db971b';

/// ログイン中ユーザー向けメッセージイベントを session scope で購読する controller です。

abstract class _$MessageEventsController extends $Notifier<MessageEventsState> {
  MessageEventsState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<MessageEventsState, MessageEventsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MessageEventsState, MessageEventsState>,
              MessageEventsState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
