import 'dart:async';
import 'dart:developer' as dev;

import 'package:meshica_mobile_app/core/normalization/string_ex.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'message_events_controller.g.dart';

/// message event stream が閉じたあと、再購読まで待つ時間です。
const _messageEventsReconnectDelay = Duration(seconds: 1);

/// ログイン中ユーザー向けメッセージイベントを session scope で購読する controller です。
@riverpod
class MessageEventsController extends _$MessageEventsController {
  // onDispose / session 変更時に _cancelMessageEventsSubscription 経由で破棄している。
  // ignore: cancel_subscriptions
  StreamSubscription<ChatMessage>? _messageEventsSubscription;
  Timer? _messageEventsReconnectTimer;
  String? _currentUserId;

  // 同じ message 内容が連続しても、利用側が別 event として判別できるようにする。
  var _eventSequence = 0;

  // いま有効な購読だけを判別し、古い購読の callback を無視するための番号。
  var _activeSubscriptionId = 0;

  /// ログイン中ユーザーが変わるたびに古い購読を止め、新しい message event stream を張ります。
  @override
  MessageEventsState build() {
    final currentUserId = ref
        .watch(currentUserIdProvider)
        .trimmedNonEmptyOrNull;
    _activeSubscriptionId += 1;
    final subscriptionId = _activeSubscriptionId;
    _currentUserId = currentUserId;
    _eventSequence = 0;
    _messageEventsReconnectTimer?.cancel();
    _cancelMessageEventsSubscription().ignore();

    ref.onDispose(() {
      _messageEventsReconnectTimer?.cancel();
      _cancelMessageEventsSubscription().ignore();
    });

    if (currentUserId == null) {
      return const MessageEventsState();
    }

    final status = _startMessageEventsSubscription(
      currentUserId: currentUserId,
      subscriptionId: subscriptionId,
      isReconnect: false,
      updateState: false,
    );

    return MessageEventsState(status: status);
  }

  /// 現在有効な購読として message event stream を開始し、開始失敗時は再接続を予約します。
  MessageEventsStatus _startMessageEventsSubscription({
    required String currentUserId,
    required int subscriptionId,
    required bool isReconnect,
    required bool updateState,
  }) {
    if (!_isActiveSubscription(subscriptionId)) {
      return const MessageEventsState().status;
    }
    if (_messageEventsSubscription != null) {
      return state.status;
    }

    final openingStatus = isReconnect
        ? MessageEventsStatus.reconnecting
        : MessageEventsStatus.connecting;
    if (updateState) {
      _setStatus(openingStatus);
    }

    try {
      final stream = ref
          .read(watchMyMessageEventsUseCaseProvider)
          .execute(currentUserId: currentUserId);

      _messageEventsSubscription = stream.listen(
        (message) => _handleMessageEvent(
          message,
          subscriptionId: subscriptionId,
        ),
        onError: (Object _, StackTrace _) {
          _handleMessageEventsClosed(subscriptionId: subscriptionId);
        },
        onDone: () {
          _handleMessageEventsClosed(subscriptionId: subscriptionId);
        },
        cancelOnError: true,
      );
    } on Exception {
      _scheduleMessageEventsReconnect(
        subscriptionId: subscriptionId,
        updateState: updateState,
      );
      return MessageEventsStatus.reconnecting;
    }

    if (updateState) {
      _setStatus(MessageEventsStatus.connected);
    }
    return MessageEventsStatus.connected;
  }

  /// アプリ復帰時に message event 購読を点検し、切れていれば即時に張り直します。
  void ensureSubscriptionOnAppResume() {
    if (!ref.mounted) {
      return;
    }

    final currentUserId = _currentUserId;
    if (currentUserId == null) {
      _messageEventsReconnectTimer?.cancel();
      _messageEventsReconnectTimer = null;
      _setStatus(MessageEventsStatus.idle);
      return;
    }

    if (_messageEventsSubscription != null) {
      return;
    }

    _messageEventsReconnectTimer?.cancel();
    _messageEventsReconnectTimer = null;
    _startMessageEventsSubscription(
      currentUserId: currentUserId,
      subscriptionId: _activeSubscriptionId,
      isReconnect: state.status != MessageEventsStatus.idle,
      updateState: true,
    );
  }

  /// 受信した message event を共有 state に流し、利用側が処理済みか判定できる連番を進めます。
  void _handleMessageEvent(
    ChatMessage message, {
    required int subscriptionId,
  }) {
    if (!_isActiveSubscription(subscriptionId)) {
      return;
    }

    _eventSequence += 1;
    state = state.copyWith(
      status: MessageEventsStatus.connected,
      latestMessage: message,
      eventSequence: _eventSequence,
    );
  }

  /// stream が error / done で閉じたとき、現在有効な購読なら再接続へ進めます。
  void _handleMessageEventsClosed({required int subscriptionId}) {
    _messageEventsSubscription = null;
    if (!_isActiveSubscription(subscriptionId)) {
      return;
    }

    _scheduleMessageEventsReconnect(
      subscriptionId: subscriptionId,
      updateState: true,
    );
  }

  /// 既存の再接続予約を置き換え、一定時間後に購読を張り直します。
  void _scheduleMessageEventsReconnect({
    required int subscriptionId,
    required bool updateState,
  }) {
    if (!_isActiveSubscription(subscriptionId)) {
      return;
    }

    if (updateState) {
      _setStatus(MessageEventsStatus.reconnecting);
    }
    _messageEventsReconnectTimer?.cancel();
    _messageEventsReconnectTimer = Timer(_messageEventsReconnectDelay, () {
      _restartMessageEventsSubscription(
        subscriptionId: subscriptionId,
      ).ignore();
    });
  }

  /// 古い購読を確実に止めたうえで、保持中のユーザー ID で stream を再購読します。
  Future<void> _restartMessageEventsSubscription({
    required int subscriptionId,
  }) async {
    await _cancelMessageEventsSubscription();
    if (!_isActiveSubscription(subscriptionId)) {
      return;
    }

    final currentUserId = _currentUserId;
    if (currentUserId == null) {
      _setStatus(MessageEventsStatus.idle);
      return;
    }

    _startMessageEventsSubscription(
      currentUserId: currentUserId,
      subscriptionId: subscriptionId,
      isReconnect: true,
      updateState: true,
    );
  }

  /// dispose 済み controller への書き込みを避けながら、接続状態だけを更新します。
  void _setStatus(MessageEventsStatus status) {
    if (!ref.mounted) {
      return;
    }

    state = state.copyWith(status: status);
  }

  /// callback が現在有効な購読から届いたものか判定します。
  bool _isActiveSubscription(int subscriptionId) {
    return ref.mounted && _activeSubscriptionId == subscriptionId;
  }

  /// stream 購読をキャンセルし、失敗時は session 遷移を止めずにログへ残します。
  Future<void> _cancelMessageEventsSubscription() async {
    final subscription = _messageEventsSubscription;
    _messageEventsSubscription = null;
    try {
      await subscription?.cancel();
    } on Exception catch (error, stackTrace) {
      dev.log(
        'Failed to cancel message events subscription',
        name: 'message_events',
        error: error,
        stackTrace: stackTrace,
      );
      // 購読停止の失敗よりも、画面や session 遷移を落とさないことを優先します。
    }
  }
}
